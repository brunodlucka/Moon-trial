public class CalculadoraUpgradeAssinaturaUseCase extends CalculadoraValoresAssinaturaUseCase {
    Decimal valorProdutoUpgrade;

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

        atualizaCicloAtualETotalMigracao(assinatura, cicloAtual);
    }

    public override Resultado calcular() {

        if(this.isentarMultaNaoCompensatoria) {
            this.resultado.multaNaoCompensatoria = 0;
        }

        if(this.isentarMultaPermanenciaMinima) {
            this.resultado.multaPermanenciaMinima = 0;
        }

        calcularSaldoDevedor();
        calcularCredito();
        calcularNovaMensalidadeDoPlanoAtual();
        calcularMensalidadeDoPlanoUpgrade();
        calcularNovaMensalidadeTotal();
        calcularNovoValorTotal();
        return this.resultado;
    }

    protected override void calcularCredito() {
        this.resultado.credito = this.fatura.valorPago / this.diariasContratadas() * this.diariasAlteradas;
    }

    private void calcularNovaMensalidadeDoPlanoAtual() {
       this.resultado.novaMensalidadePlanoAtual = ((diariasContratadas() - this.diariasAlteradas) * valorDiariaMensal());
    }

    private void calcularMensalidadeDoPlanoUpgrade() {
        this.resultado.mensalidadePlanoUpgrade = this.valorProdutoUpgrade * this.diariasAlteradas / (this.resultado.totalCiclos - this.resultado.cicloAtual);
     }

    protected override void calcularNovaMensalidadeTotal() {
        this.resultado.novaMensalidade = this.resultado.novaMensalidadePlanoAtual
        +
        this.resultado.mensalidadePlanoUpgrade
        -
        (this.resultado.credito / (this.resultado.totalCiclos - this.resultado.cicloAtual));
        system.debug('Nova Mensalidade:' + resultado.novaMensalidade.format());
    }
}