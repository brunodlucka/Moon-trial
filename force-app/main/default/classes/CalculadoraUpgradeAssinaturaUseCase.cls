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
        Decimal credito = 0;
        Decimal valorPagoRecente = 0;
        Decimal vpAtual = 0;

        List<Item_de_manutencao__c> itensValoresPagos = this.itemDeManutRepo.obterValoresPagosGeradosPelaAssinatura(this.assinatura.Id);

        // calcula o proporcional relacionado aos creditos anteriores
        if (!itensValoresPagos.isEmpty()) {
            for (Item_de_manutencao__c imVp : itensValoresPagos) {
                if (valorPagoRecente == 0) {
                    credito += imVp.ValorTotal__c / imVp.Quantidade__c * this.diariasAlteradas;
                } else {
                    Decimal valorPagoDelta = imVp.ValorTotal__c - valorPagoRecente;
                    credito += valorPagoDelta / imVp.Quantidade__c * this.diariasAlteradas;
                }

                valorPagoRecente = imVp.ValorTotal__c;
            }
        }

        // calcula o crédito para o momento da manutenção
        if (this.fatura.valorPago > 0 && this.fatura.valorPago - valorPagoRecente == 0)
            vpAtual = this.fatura.valorPago;
        else if (this.fatura.valorPago > 0 && this.fatura.valorPago - valorPagoRecente > 0)
            vpAtual = this.fatura.valorPago - valorPagoRecente;

        credito += vpAtual / diariasContratadas() * this.diariasAlteradas;
        
        this.resultado.credito = credito;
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