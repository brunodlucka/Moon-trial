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

    protected override void calcularNovaMensalidadeTotal() {
        Decimal totalCredito = 0;
        Decimal totalDebito = 0;
        List<Item_de_manutencao__c> itensCredito = this.itemDeManutRepo.obterItensDeManutencaoDescontoAbatimentoAssinaturaRestantes(this.assinatura.Id);
        List<Item_de_manutencao__c> itensDebito = this.itemDeManutRepo.obterItensDeManutencaoMultasAssinaturaRestantes(this.assinatura.Id);

        for (Item_de_manutencao__c itemCredito : itensCredito) {
            if (itemCredito.RecordTypeId == ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO) {
                totalCredito += assinatura.SBQQ__NetPrice__c * (diariasContratadas() - this.diariasAlteradas) / assinatura.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c * (itemCredito.ValorPercentual__c / 100) * itemCredito.CiclosRestantes__c;
            } else {
                totalCredito += (itemCredito.ValorTotal__c - itemCredito.ValorUtilizado__c);
            }
        }

        for (Item_de_manutencao__c itemDebito : itensDebito) {
            totalDebito += (itemDebito.ValorTotal__c - itemDebito.ValorUtilizado__c);
        }

        System.debug('Valores de credito (descontos e abatimentos) restantes: ' + totalCredito);
        System.debug('Valores de debito (multa) restantes: ' + totalDebito);

        Decimal novoValorMensal = (diariasContratadas() - this.diariasAlteradas) * valorMensalDiaria();
        System.debug('Novo valor mensalidade: ' + novoValorMensal);

        Decimal valorTotalDebitos = (novoValorMensal * (this.resultado.totalCiclos - this.resultado.cicloAtual)) + this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima + totalDebito;
        System.debug('valor total debitos: ' + valorTotalDebitos);
        Decimal valorTotalCreditos = this.resultado.credito + totalCredito;
        System.debug('valor total creditos: ' + valorTotalCreditos);

        this.resultado.novaMensalidade = (valorTotalDebitos - valorTotalCreditos) / (this.resultado.totalCiclos - this.resultado.cicloAtual);
        System.debug('Novo valor mensalidade (considerando os debitos e creditos): ' + this.resultado.novaMensalidade);
        // this.resultado.novaMensalidade = ((diariasContratadas() - this.diariasAlteradas) * valorMensalDiaria()) +
        // ((this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima) / (this.resultado.totalCiclos - this.resultado.cicloAtual)) -
        // (this.resultado.credito / (this.resultado.totalCiclos - this.resultado.cicloAtual));
    }
}