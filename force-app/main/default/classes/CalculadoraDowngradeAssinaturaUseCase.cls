public class CalculadoraDowngradeAssinaturaUseCase extends CalculadoraValoresAssinaturaUseCase {

    Decimal valorProdutoDowngrade;

    public CalculadoraDowngradeAssinaturaUseCase(SBQQ__Subscription__c assinatura, Integer diariasAlteradas, Integer totalCiclos, Integer cicloAtual, Decimal valorProdutoDowngrade) {
        this.assinatura = assinatura;
        this.diariasAlteradas = diariasAlteradas;
        this.isentarMultaNaoCompensatoria = false;
        this.isentarMultaPermanenciaMinima = false;
        this.valorProdutoDowngrade = valorProdutoDowngrade;
        this.resultado = new Resultado(totalCiclos, cicloAtual);
        this.fatura = new Fatura();
        this.subscriptionRepo = new SubscriptionRepository();
        this.faturaCallOut = new FaturaVindiCallout();

        atualizaCicloAtualETotalMigracao(assinatura, cicloAtual);
        checarCasoDeMigracaoNovosPlanos();
    }

    public override Resultado calcular() {
        calcularSaldoDevedor();
        calcularMultaNaoCompensatoria();
        calcularMultaDePermanenciaMinima(this.assinatura.Valor_do_desconto_por_diaria__c);

        if(this.isentarMultaNaoCompensatoria) {
            this.resultado.multaNaoCompensatoria = 0;
        }

        if(this.isentarMultaPermanenciaMinima) {
            this.resultado.multaPermanenciaMinima = 0;
        }

        calcularCredito();
        calcularNovaMensalidadeDoPlanoAtual();
        calcularMensalidadeDoPlanoDowngrade();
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

    private void calcularMensalidadeDoPlanoDowngrade() {
        this.resultado.mensalidadePlanoDowngrade = this.valorProdutoDowngrade * this.diariasAlteradas / (this.resultado.totalCiclos - this.resultado.cicloAtual);
     }

    protected override void calcularNovaMensalidadeTotal() {
        this.resultado.novaMensalidade = this.resultado.novaMensalidadePlanoAtual
        +
        this.resultado.mensalidadePlanoDowngrade
        +
        ((this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima) / (this.resultado.totalCiclos - this.resultado.cicloAtual))
        -
        (this.resultado.credito / (this.resultado.totalCiclos - this.resultado.cicloAtual));
        system.debug('Nova Mensalidade:' + resultado.novaMensalidade.format());
    }
}