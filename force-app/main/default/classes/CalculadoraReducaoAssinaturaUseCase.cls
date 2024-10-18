public  class CalculadoraReducaoAssinaturaUseCase extends CalculadoraValoresAssinaturaUseCase {

    public CalculadoraReducaoAssinaturaUseCase(SBQQ__Subscription__c assinatura, Integer diariasAlteradas, AssinaturaVindiCallout.ProductItem productItem) {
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
        
        calcularValorMensal();
        calcularValorTotal();
        calcularCredito();
        calcularNovaMensalidadeTotal();
        calcularNovoValorTotal();
        return this.resultado;
    }

    protected override void calcularCredito() {
        this.resultado.credito = this.fatura.valorPago / this.diariasContratadas() * this.diariasAlteradas;
    }

    protected override void calcularNovaMensalidadeTotal() {

        this.resultado.novaMensalidade = ((diariasContratadas() - this.diariasAlteradas) * valorMensalDiaria()) +
        ((this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima) / (this.resultado.totalCiclos - this.resultado.cicloAtual)) -
        (this.resultado.credito / (this.resultado.totalCiclos - this.resultado.cicloAtual));
        
    }
}