public class CalculadoraUpgradeAssinaturaUseCase extends CalculadoraValoresAssinaturaUseCase {
    Decimal valorProdutoUpgrade;
    CartaDeCreditoRepository cartaDeCreditoRepo;
    ItemDeManutencaoRepository itemDeManutRepo;

    public CalculadoraUpgradeAssinaturaUseCase(SBQQ__Subscription__c assinatura, Integer diariasAlteradas, Integer totalCiclos, Integer cicloAtual, Decimal valorProdutoUpgrade) {
        this.assinatura = assinatura;
        this.diariasAlteradas = diariasAlteradas;
        this.isentarMultaNaoCompensatoria = true;
        this.isentarMultaPermanenciaMinima = true;
        this.valorProdutoUpgrade = valorProdutoUpgrade;
        this.resultado = new Resultado(totalCiclos, cicloAtual);
        this.fatura = new Fatura();
        this.subscriptionRepo = new SubscriptionRepository();
        this.faturaCallOut = new FaturaVindiCallout();
        this.cartaDeCreditoRepo = new CartaDeCreditoRepository();
        this.itemDeManutRepo = new ItemDeManutencaoRepository();

        atualizaCicloAtualETotalMigracao(assinatura, cicloAtual);
        checarCasoDeMigracaoNovosPlanos();
    }

    public override Resultado calcular() {

        if(this.isentarMultaNaoCompensatoria) {
            this.resultado.multaNaoCompensatoria = 0;
        }

        if(this.isentarMultaPermanenciaMinima) {
            this.resultado.multaPermanenciaMinima = 0;
        }

        calcularSaldoDevedor();

        this.resultado.valorPago = fatura.valorPago;
        this.resultado.ciclosPagos = fatura.ciclosPagos;
        
        calcularCredito();
        calcularNovaMensalidadeDoPlanoAtual();
        calcularMensalidadeDoPlanoUpgrade();
        calcularNovaMensalidadeTotal();
        calcularNovoValorTotal();
        return this.resultado;
    }

    protected override void calcularCredito() {
        Item_de_manutencao__c itemDeManutencaoValoresPagos = this.itemDeManutRepo.obterItemDeManutencaoValoresPagosMaisRecente(this.assinatura.Id);
        Decimal valorPagoRecente = itemDeManutencaoValoresPagos?.ValorTotal__c ?? 0;
        Decimal ciclosPagoRecente = itemDeManutencaoValoresPagos?.CiclosTotais__c ?? 0;
        Decimal valorPagoDelta = this.fatura.valorPago - valorPagoRecente;
        System.debug('Valor pago delta: ' + valorPagoDelta);
        Decimal ciclosPagosDelta = this.fatura.ciclosPagos - ciclosPagoRecente;
        System.debug('ciclos pagos delta: ' + ciclosPagosDelta);
        Decimal novoValorCredito = valorPagoDelta - (this.assinatura.SBQQ__NetPrice__c * (diariasContratadas() - this.diariasAlteradas) / this.assinatura.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c * ciclosPagosDelta);
        System.debug('novo valor de credito: ' + novoValorCredito);
        this.resultado.credito = novoValorCredito < 0 ? 0 : novoValorCredito;
    }

    private void calcularNovaMensalidadeDoPlanoAtual() {
       this.resultado.novaMensalidadePlanoAtual = ((diariasContratadas() - this.diariasAlteradas) * valorDiariaMensal());
    }

    private void calcularMensalidadeDoPlanoUpgrade() {
        this.resultado.mensalidadePlanoUpgrade = this.valorProdutoUpgrade * this.diariasAlteradas / (this.resultado.totalCiclos - this.resultado.cicloAtual);
     }

    protected override void calcularNovaMensalidadeTotal() {
        this.resultado.totalCreditoRestante = 0;
        this.resultado.totalDebitoRestante = 0;
        List<Item_de_manutencao__c> itensCredito = this.itemDeManutRepo.obterItensDeManutencaoDescontoAbatimentoAssinaturaRestantes(this.assinatura.Id);
        List<Item_de_manutencao__c> itensDebito = this.itemDeManutRepo.obterItensDeManutencaoMultasAssinaturaRestantes(this.assinatura.Id);

        for (Item_de_manutencao__c itemCredito : itensCredito) {
            if (itemCredito.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO) {
                this.resultado.totalCreditoRestante += this.assinatura.SBQQ__NetPrice__c * (diariasContratadas() - this.diariasAlteradas) / this.assinatura.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c * (itemCredito.ValorPercentual__c / 100) * itemCredito.CiclosRestantes__c;
            } else {
                this.resultado.totalCreditoRestante += (itemCredito.ValorTotal__c - itemCredito.ValorUtilizado__c);
            }
        }

        for (Item_de_manutencao__c itemDebito : itensDebito) {
            this.resultado.totalDebitoRestante += (itemDebito.ValorTotal__c - itemDebito.ValorUtilizado__c);
        }

        this.resultado.novaMensalidadeBruto = this.resultado.novaMensalidadePlanoAtual + this.resultado.mensalidadePlanoUpgrade;


        Decimal valorTotalDebitos = (this.resultado.novaMensalidadeBruto * (this.resultado.totalCiclos - this.resultado.cicloAtual)) + this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima + this.resultado.totalDebitoRestante;
        Decimal valorTotalCreditos = this.resultado.credito + this.resultado.totalCreditoRestante;

        this.resultado.novaMensalidade = (valorTotalDebitos - valorTotalCreditos) / (this.resultado.totalCiclos - this.resultado.cicloAtual);
        System.debug('Novo valor mensalidade (considerando os debitos e creditos): ' + this.resultado.novaMensalidade);
    }
}