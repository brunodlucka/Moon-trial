/**
 * @Author: Gabriel Oliveira / Bruno Pereira
 * @Descrição: inicio do processo de 
 *             cancelamento de Assinaturas.
 * @Data: 10/03/2022
 */

public class CalculadoraCancelamentoAssinaturaUseCase extends CalculadoraValoresAssinaturaUseCase {

    Integer numAssinaturasAtivas;
    Date dataInicioContratoPai;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    ContratoPaiRepository contratoPaiRepo;

    public CalculadoraCancelamentoAssinaturaUseCase(SBQQ__Subscription__c assinatura, Integer diariasNaoUtilizadas, Integer totalCiclos, Integer numAssinaturasAtivas, Date dataInicioContratoPai) {
        this.assinatura = assinatura;
        this.diariasAlteradas = diariasNaoUtilizadas; // no cenário de Cancelamento, diariasNaoUtilizadas serão utilizadas no lugar de diariasAlteradas para o cálculo de multa não compensatória
        this.isentarMultaNaoCompensatoria = false;
        this.isentarMultaPermanenciaMinima = true;
        this.isentarMultaAdesao = true;
        this.numAssinaturasAtivas = numAssinaturasAtivas;
        this.dataInicioContratoPai = dataInicioContratoPai;
        this.resultado = new Resultado(totalCiclos, 0);
        this.faturaCallOut = new FaturaVindiCallout();
        this.fatura = new Fatura();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.subscriptionRepo = new SubscriptionRepository();
    }

    public override Resultado calcular() {

        FaturaVindiCallout.BillResponse billResponse = consultarFaturas();

        verificarPagamentoDaAssinatura(billResponse);
        verificarPagamentoDasMultas(billResponse);

        calcularDebitosPendentes();

        preencherIdsMultasEmAbertoNaVindi();

        calcularMultaNaoCompensatoria();
        calcularMultaDePermanenciaMinima(this.assinatura.Valor_do_desconto_por_diaria__c);

        if(this.isentarMultaNaoCompensatoria) {
            this.resultado.multaNaoCompensatoria = 0;
        }

        if(this.isentarMultaPermanenciaMinima) {
            this.resultado.multaPermanenciaMinima = 0;
        }

        this.resultado.valorPago = fatura.valorPago;
        this.resultado.ciclosPagos = fatura.ciclosPagos;

        if(!isUltimaAssinatura()) {
            this.resultado.multaAdesao = 0;
            return calcularSaldoFinal();
        }

        if(clientePagouTaxaAdesao()) {
            this.resultado.multaAdesao = 0;
            return calcularSaldoFinal();
        }

        calcularMultaDeAdesao();

        if(this.isentarMultaAdesao) {
            this.resultado.multaAdesao = 0;
        }

        return calcularSaldoFinal();
    }

    protected override void calcularMultaDePermanenciaMinima(Decimal desconto) {
        this.valorDescontoPermanenciaMinima = desconto == null ? 0 : desconto;
        this.resultado.multaPermanenciaMinima = (((this.valorDescontoPermanenciaMinima) / this.resultado.totalCiclos) * ciclosRestantes() * diariasNaoUtilizadas());
    }

    private void calcularMultaDeAdesao() {
        Integer diferencaMeses;
        if(Date.Today().DAY() >= this.dataInicioContratoPai.DAY() ) {
            diferencaMeses = Date.today().addMonths(1).monthsBetween(this.dataInicioContratoPai.addMonths(12));
        }else{
            diferencaMeses = Date.today().monthsBetween(this.dataInicioContratoPai.addMonths(12));
        }

        if(diferencaMeses > 0) {
            this.resultado.multaAdesao = (valorProdutoAdesao() / 12) * diferencaMeses;
        }else{
            this.resultado.multaAdesao = 0;
        }
    }

    protected override FaturaVindiCallout.BillResponse consultarFaturas() {
        String DATA_ANTERIOR_CARGA_LEGADO = '01/01/2023'; 
        /* alterado para o primeiro dia do ano para manter uma margem de segurança,
        já que a migração durou alguns dias e poderiam existir clientes com a data de criação 
        antes da data que estava definida anteriormente na constante (14/01/2023) */
        String dataEmissao = cancelamentoDeLegado() ? DATA_ANTERIOR_CARGA_LEGADO : this.assinatura.CreatedDate.format().substringBefore(' ');
        String assinaturaVindiId = this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        return this.faturaCallOut.consultarFaturasPagas(assinaturaVindiId, dataEmissao);
    }

    private Boolean cancelamentoDeLegado() { return this.assinatura.SBQQ__OriginalQuoteLine__r?.Ciclos_totais_Legado__c != null;}
    private Decimal ciclosRestantes() {return this.resultado.totalCiclos - this.fatura.ciclosPagos;}
    private Decimal diariasNaoUtilizadas() {return this.assinatura.DiariasNaoUtilizadas__c;}
    private Decimal diariasUtilizadas() {return this.assinatura.DiariasUtilizadas__c;}
    private Decimal valorDiariasUtilizadas() {return diariasUtilizadas() * this.assinatura.SBQQ__NetPrice__c;}
    private Decimal totalMultas() {return this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima + this.resultado.multaAdesao;}
    private Boolean isUltimaAssinatura() {return this.numAssinaturasAtivas == 1;}
    private Boolean clientePagouTaxaAdesao() {return !this.contratoPaiRepo.obterPor(assinatura.SBQQ__Account__c).Isento_Taxa_Adesao__c;}

    private Decimal valorProdutoAdesao() {
        SBQQ__Quote__c cotacao = this.quoteRepo.obterCotacaoDeAdesaoMaisRecenteDa(this.assinatura.SBQQ__Account__c);
        return this.quoteLineRepo.obterPor(cotacao.Id, ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO).SBQQ__ListPrice__c;
    }

    private void calcularDebitosPendentes() {
        this.resultado.debitosPendentes = this.fatura.valorMultas - this.fatura.multasPagas;
    }

    private void preencherIdsMultasEmAbertoNaVindi() {
        this.resultado.idsMultasEmAberto = this.fatura.idsMultasEmAberto;
    }

    private Resultado calcularSaldoFinal() {
        this.resultado.saldoFinal = (this.fatura.valorPago - totalMultas() - valorDiariasUtilizadas() - this.resultado.debitosPendentes);
        return resultado;
    }

    public FaturaVindiCallout.BillResponse consultarFaturasPagas() {
        String assinaturaVindiId = this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        return this.faturaCallOut.consultarFaturasPagas(assinaturaVindiId, this.assinatura.CreatedDate.format().substringBefore(' '));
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
}