public  class CalculadoraReducaoAssinaturaUseCase extends CalculadoraValoresAssinaturaUseCase {

    ItemDeManutencaoRepository itemDeManutRepo;

    public CalculadoraReducaoAssinaturaUseCase(SBQQ__Subscription__c assinatura, Integer diariasAlteradas, AssinaturaVindiCallout.ProductItem productItem) {
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
        this.assinatura = assinatura;
        this.diariasAlteradas = diariasAlteradas;
        this.isentarMultaNaoCompensatoria = false;
        this.isentarMultaPermanenciaMinima = false;
        this.resultado = new Resultado(productItem.cycles, productItem.uses);
        this.faturaCallOut = new FaturaVindiCallout();
        this.billResponse = new FaturaVindiCallout.BillResponse();
        this.fatura = new Fatura();
        this.productItem = productItem;
        atualizaCicloAtualETotalMigracao(assinatura, productItem.uses);
        checarCasoDeMigracaoNovosPlanos();
    }

    public override Resultado calcular() {
        calcularSaldoDevedor();
        calcularMultaNaoCompensatoria();
        calcularMultaDePermanenciaMinima(this.assinatura.Valor_do_desconto_por_diaria__c);
        calcularValorTotalFaturasEmAberto();

        if(this.isentarMultaNaoCompensatoria) {
            this.resultado.multaNaoCompensatoriaIsentada = this.resultado?.multaNaoCompensatoria == null ? 0 : this.resultado.multaNaoCompensatoria;
            this.resultado.multaNaoCompensatoria = 0;
        }

        if(this.isentarMultaPermanenciaMinima) {
            this.resultado.multaPermanenciaMinima = 0;
        }

        this.resultado.valorPago = fatura.valorPago;
        this.resultado.ciclosPagos = fatura.ciclosPagos;
        
        calcularValorMensal();
        calcularValorTotal();
        calcularCredito();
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

        this.resultado.novaMensalidadeBruto = (diariasContratadas() - this.diariasAlteradas) * valorMensalDiaria();

        Decimal valorTotalDebitos = (this.resultado.novaMensalidadeBruto * (this.resultado.totalCiclos - this.resultado.cicloAtual)) + this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima + this.resultado.totalDebitoRestante;
        Decimal valorTotalCreditos = this.resultado.credito + this.resultado.totalCreditoRestante;

        this.resultado.novaMensalidade = (valorTotalDebitos - valorTotalCreditos) / (this.resultado.totalCiclos - this.resultado.cicloAtual);
        System.debug('Novo valor mensalidade (considerando os debitos e creditos): ' + this.resultado.novaMensalidade);
        // this.resultado.novaMensalidade = ((diariasContratadas() - this.diariasAlteradas) * valorMensalDiaria()) +
        // ((this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima) / (this.resultado.totalCiclos - this.resultado.cicloAtual)) -
        // (this.resultado.credito / (this.resultado.totalCiclos - this.resultado.cicloAtual));
    }
}