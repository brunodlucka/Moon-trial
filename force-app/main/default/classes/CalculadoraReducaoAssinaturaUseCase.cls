public  class CalculadoraReducaoAssinaturaUseCase extends CalculadoraValoresAssinaturaUseCase {

    public CalculadoraReducaoAssinaturaUseCase(SBQQ__Subscription__c assinatura, Integer diariasAlteradas, Integer totalCiclos, Integer cicloAtual) {
        this.assinatura = assinatura;
        this.diariasAlteradas = diariasAlteradas;
        this.isentarMultaNaoCompensatoria = false;
        this.isentarMultaPermanenciaMinima = false;
        this.resultado = new Resultado(totalCiclos, cicloAtual);
        this.faturaCallOut = new FaturaVindiCallout();
        this.fatura = new Fatura();
        atualizaCicloAtualETotalMigracao(assinatura, cicloAtual);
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
        calcularNovaMensalidadeTotal();
        calcularNovoValorTotal();
        return this.resultado;
    }

    protected override void calcularCredito() {
        this.resultado.credito = this.assinatura.SBQQ__NetPrice__c * this.diariasAlteradas * this.resultado.cicloAtual / this.resultado.totalCiclos;
    }

    protected override void calcularNovaMensalidadeTotal() {
        system.debug('RESULTADO:' + resultado);

        this.resultado.novaMensalidade = ((diariasContratadas() - this.diariasAlteradas) * valorDiariaMensal())
        +
        ((this.resultado.multaNaoCompensatoria + this.resultado.multaPermanenciaMinima) / (this.resultado.totalCiclos - this.resultado.cicloAtual))
        -
        (this.resultado.credito / (this.resultado.totalCiclos - this.resultado.cicloAtual));
        system.debug('Nova Mensalidade:' + resultado.novaMensalidade.format());
    }
}