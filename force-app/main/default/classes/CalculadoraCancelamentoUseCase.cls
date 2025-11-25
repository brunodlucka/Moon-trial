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

    ItemDeManutencaoRepository itemDeManutencaoRepo;

    public CalculadoraCancelamentoUseCase(Log log, List<CalculadoraCancelamentoModel> calculadoraCancelamentoListModel, Map<Id, Integer> mapAssinaturasCiclos, Boolean isentarMultaNaoCompensatoria, String assinaturaVindiId) {
        this.log = log;
        this.calculadoraCancelamentoListModel = calculadoraCancelamentoListModel;
        this.mapAssinaturasCiclos = mapAssinaturasCiclos;
        this.isentarMultaNaoCompensatoria = isentarMultaNaoCompensatoria;
        this.assinaturaVindiId = assinaturaVindiId;
        this.faturaCallOut = new FaturaVindiCallout(log);
        this.subscriptionRepo = new SubscriptionRepository();
        this.itemDeManutencaoRepo = new ItemDeManutencaoRepository();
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
            calcularDebitosPendentes(this.assinatura?.Id);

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

            List<Asset> ativosUtilizadosSubMigrada = [SELECT Id FROM Asset WHERE Status IN ('Reservado' , 'Utilizado' , 'Convertido') 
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

    private void calcularDebitosPendentes(Id assinaturaId) {

        List<Item_de_manutencao__c> multas = this.itemDeManutencaoRepo.obterItensDeManutencaoMultasAssinaturaRestantes(assinaturaId);

        this.resultado.debitosPendentes = 0;

        if(!multas.isEmpty()){
            for (Item_de_manutencao__c multa : multas) {
                this.resultado.debitosPendentes += multa.ValorRestante__c;
            }
        }

        // calcular debitos pendentes oriundos de assinaturas predecessoras
        Set<Id> assinaturaIdsAnteriores = new Set<Id>();
        Case casoManutencaoBaseadoNaAssinaturaAtual = this.caseRepo.obterCasoRelacionadoPelaAssinaturaGerada(assinaturaId);

        while (casoManutencaoBaseadoNaAssinaturaAtual != null) {   
            if (casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__c != null && casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__r.Status__c != SubscriptionPickListsValues.ATIVO) {
                assinaturaIdsAnteriores.add(casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__c);
                casoManutencaoBaseadoNaAssinaturaAtual = this.caseRepo.obterCasoRelacionadoPelaAssinaturaGerada(casoManutencaoBaseadoNaAssinaturaAtual.Assinatura__c);
            } else {
                casoManutencaoBaseadoNaAssinaturaAtual = null;
            }
        }

        List<Item_de_manutencao__c> itensDebitoPendentesAnteriores = this.itemDeManutencaoRepo.obterItensDebitosPendentesParaCancelamento(assinaturaIdsAnteriores);
        for (Item_de_manutencao__c itemAnterior : itensDebitoPendentesAnteriores) {
            this.resultado.debitosPendentes += itemAnterior.ValorRestante__c;
        }
    }

    private void calcularSaldoFinal() {
        this.resultado.saldoFinal = (this.fatura.valorPago - this.resultado.multaNaoCompensatoria - valorDiariasUtilizadas() - this.resultado.debitosPendentes);
    }

    public FaturaVindiCallout.BillResponse consultarFaturasPagas() {
        String consultaUrl = String.format('status=paid+AND+subscription_id={0}', new String[] { this.assinaturaVindiId });
        return this.faturaCallOut.consultarFaturasVindi(consultaUrl);
    }

    private Boolean isIdenficadorValido(String newValue) {return String.isNotBlank(newValue) && String.isNotBlank(newValue.substringBefore('@')) && String.isNotBlank(newValue.substringAfter('@'));}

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