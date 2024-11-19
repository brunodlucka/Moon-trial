/**
 * UseCase utilizada para calcular o cancelamento de uma lista de assinaturas (CalculadoraCancelamentoModel) 
 * Finalidade: Essa UseCase é chamada pela CalculadoraCancelamentoController e nela são calculados todos os valores 
 *             para cada assinatura que estiver na lista de entrada (calculadoraCancelamentoListModel).
 *             
 *             Essa UseCase também está sendo utilizada pela CancelamentoInvoluntarioScheduler 
 *             para calcular as assinaturas que serão canceladas involuntariamente.
 * Autor: Leonardo Barão
 * Data: 04/09/2023
 */
public class CalculadoraCancelamentoUseCase extends CalculadoraValoresAssinaturaUseCase {

    Log log;
    List<CalculadoraCancelamentoModel> calculadoraCancelamentoListModel;
    Map<Id, Integer> mapAssinaturasCiclos;
    String assinaturaVindiId;

    Map<Integer, Integer> mapSubsCiclos;

    public CalculadoraCancelamentoUseCase(Log log, List<CalculadoraCancelamentoModel> calculadoraCancelamentoListModel, Map<Id, Integer> mapAssinaturasCiclos, Boolean isentarMultaNaoCompensatoria, String assinaturaVindiId) {
        this.log = log;
        this.calculadoraCancelamentoListModel = calculadoraCancelamentoListModel;
        this.mapAssinaturasCiclos = mapAssinaturasCiclos;
        this.isentarMultaNaoCompensatoria = isentarMultaNaoCompensatoria;
        this.assinaturaVindiId = assinaturaVindiId;
        this.faturaCallOut = new FaturaVindiCallout(log);
        this.subscriptionRepo = new SubscriptionRepository();
    }

    public void setMapSubsCiclos(Map<Integer, Integer> mapSubsCiclos) {
        this.mapSubsCiclos = mapSubsCiclos;
    }

    public override void calcularCancelamento() {

        FaturaVindiCallout.BillResponse billResponse = consultarFaturasPagas();

        for (CalculadoraCancelamentoModel calcModel : this.calculadoraCancelamentoListModel) {
            this.assinatura = calcModel.assinatura;
            checarCasoDeMigracaoNovosPlanos();
            
            this.diariasAlteradas = diariasNaoUtilizadas();
            this.fatura = new Fatura();

            // utilizando total de ciclos da assinatura que foi migrada pelos novos planos
            String productItemSubMigrada = obterIdVindiItemAssinaturaMigrada();
            if (String.isNotEmpty(productItemSubMigrada)) {
                Integer totalCiclosSubMigrada = this.mapSubsCiclos.get(Integer.valueOf(productItemSubMigrada)) ?? 0;

                this.resultado = new Resultado(totalCiclosSubMigrada, 0);
            } else {
                this.resultado = new Resultado(mapAssinaturasCiclos.get(calcModel.assinatura.Id), 0);
            }
            
            this.resultado.multaNaoCompensatoria = 0;

            verificarPagamentoDaAssinatura(billResponse);
            verificarPagamentoDasMultas(billResponse);
            calcularDebitosPendentes();
            preencherIdsMultasEmAbertoNaVindi();

            if (!this.isentarMultaNaoCompensatoria) { calcularMultaNaoCompensatoria(); }

            this.resultado.valorPago = fatura.valorPago;
            this.resultado.ciclosPagos = fatura.ciclosPagos;

            calcularSaldoFinal();
            preencheModeloDaCalculadoraDeCancelamento(calcModel, this.resultado);
        }
    }

    private Integer diariasNaoUtilizadas() { return this.assinatura?.DiariasNaoUtilizadas__c != null ? Integer.valueOf(this.assinatura.DiariasNaoUtilizadas__c) : 0; }
    
    private Decimal valorDiariasUtilizadas() { 
        Decimal valorDiariasUtilizadas = 0;

        if (this.casoMigracao != null) {
            valorDiariasUtilizadas += this.casoMigracao.Assinatura__r.DiariasUtilizadas__c * this.casoMigracao.Assinatura__r.SBQQ__NetPrice__c;

            List<Asset> ativosUtilizadosSubMigrada = [SELECT Id 
                                                        FROM Asset 
                                                        WHERE Status IN ('Reservado' , 'Utilizado' , 'Convertido') 
                                                        AND Resgate__c != null
                                                        AND SBQQ__CurrentSubscription__c =: this.assinatura.Id];
            
            valorDiariasUtilizadas += ativosUtilizadosSubMigrada.size() * this.assinatura.SBQQ__NetPrice__c;
        } else {
            Integer diariasUtilizadas = this.assinatura?.DiariasUtilizadas__c?.intValue() ?? 0;
            Decimal valorLiquidoSub = this.assinatura?.SBQQ__NetPrice__c ?? 0;
            valorDiariasUtilizadas = diariasUtilizadas * valorLiquidoSub;
        }

        return valorDiariasUtilizadas;
    }

    private void calcularDebitosPendentes() {
        this.resultado.debitosPendentes = this.fatura.valorMultas - this.fatura.multasPagas;
    }

    private void preencherIdsMultasEmAbertoNaVindi() {
        this.resultado.idsMultasEmAberto = this.fatura.idsMultasEmAberto;
    }

    private void calcularSaldoFinal() {
        this.resultado.saldoFinal = (this.fatura.valorPago - this.resultado.multaNaoCompensatoria - valorDiariasUtilizadas() - this.resultado.debitosPendentes);
    }

    public FaturaVindiCallout.BillResponse consultarFaturasPagas() {
        String consultaUrl = String.format('status=paid+AND+subscription_id={0}', new String[] { this.assinaturaVindiId });
        return this.faturaCallOut.consultarFaturasVindi(consultaUrl);
    }

    private void verificarPagamentoDasMultas(FaturaVindiCallout.BillResponse billResponse) {
        obterMultasVinculadas(); 

        for(FaturaVindiCallout.Bill bill : billResponse.bills) {
            for(FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                for(String idMulta : this.fatura.idsMultasEmAberto) {
                    if(produtoExistente(billItem, idMulta)) {
                        this.fatura.multasPagas += Decimal.valueOf(billItem.amount);
                    }
                }
            }
        }
    }

    public void obterMultasVinculadas() {
        if(Test.isRunningTest()) { // Não é possível acessar o campo NewValue no objeto SBQQ__Subscription__History em uma classe de teste
            preencherMultasEmClasseDeTeste();
            return;
        }

        List<SBQQ__Subscription__History> registrosDoHistorico = this.subscriptionRepo.obterHistoricoDa(this.assinatura.Id);
        if(registrosDoHistorico.IsEmpty() || registrosDoHistorico == null)
            return;

        for (SBQQ__Subscription__History registro : registrosDoHistorico) {
            String newValue = String.valueOf(registro.NewValue);
            if(isIdenficadorValido(newValue)) {
                this.fatura.valorMultas += Decimal.valueOf(newValue.substringAfter('@').replace('.', '').replace(',', '.'));
                this.fatura.idsMultasEmAberto.add(newValue.substringBefore('@'));
            }
        }
    }

    private Boolean isIdenficadorValido(String newValue) {return String.isNotBlank(newValue) && String.isNotBlank(newValue.substringBefore('@')) && String.isNotBlank(newValue.substringAfter('@'));}

    private void preencherMultasEmClasseDeTeste() {
        this.fatura.valorMultas = 3000;
        this.fatura.idsMultasEmAberto = new List<String>{'799523', '799524'};
    }

    private void preencheModeloDaCalculadoraDeCancelamento(CalculadoraCancelamentoModel modelCalculadora, Resultado resultadoCalculadora) {
        modelCalculadora.debitosPendentes = resultadoCalculadora.debitosPendentes;
        modelCalculadora.valorDiariasUtilizadas = valorDiariasUtilizadas();
        modelCalculadora.idsMultasEmAberto = resultadoCalculadora.idsMultasEmAberto;
        modelCalculadora.multaNaoCompensatoria = resultadoCalculadora.multaNaoCompensatoria;
        modelCalculadora.ciclosPagos = Integer.valueOf(resultadoCalculadora.ciclosPagos);
        modelCalculadora.totalCiclos = resultadoCalculadora.totalCiclos;
        modelCalculadora.valorPago = resultadoCalculadora.valorPago;
        modelCalculadora.saldoFinal = resultadoCalculadora.saldoFinal;
    }
}