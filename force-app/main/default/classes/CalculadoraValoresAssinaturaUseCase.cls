public virtual class CalculadoraValoresAssinaturaUseCase {
    private final Decimal percentualMultaNaoCompensatoria = 0.2; //valor correto - parametrizar
    protected Decimal valorDescontoPermanenciaMinima;
    protected Fatura fatura;
    protected Boolean isentarMultaNaoCompensatoria {get; protected set;}
    protected Boolean isentarMultaPermanenciaMinima {get; protected set;}
    protected Boolean isentarMultaAdesao {get; protected set;}
    protected SBQQ__Subscription__c assinatura;
    protected Integer diariasAlteradas;
    protected Resultado resultado {get; protected set;}

    protected FaturaVindiCallout faturaCallOut;
    protected SubscriptionRepository subscriptionRepo;

    public void isentarMultaNaoCompensatoria() {
        this.isentarMultaNaoCompensatoria = true;
    }

    public void isentarMultaPermanenciaMinima() {
        this.isentarMultaPermanenciaMinima = true;
    }

    public void isentarMultaAdesao() {
        this.isentarMultaAdesao = true;
    }

    public virtual Resultado calcular() { return null;}

    protected void calcularMultaNaoCompensatoria() {
		system.debug('valorDiaria:' + valorDiaria());
        system.debug('diariasAlteradas:' + this.diariasAlteradas);
        system.debug('percentualMultaNaoCompensatoria:' + this.percentualMultaNaoCompensatoria);
        this.resultado.multaNaoCompensatoria = valorDiaria() * this.diariasAlteradas * this.percentualMultaNaoCompensatoria;
        system.debug('Multa Nao Compensatoria:' + resultado.multaNaoCompensatoria.format());
    }

    protected virtual void calcularMultaDePermanenciaMinima(Decimal desconto) {
        this.valorDescontoPermanenciaMinima = desconto == null ? 0 : desconto;
        this.resultado.multaPermanenciaMinima =  (this.valorDescontoPermanenciaMinima * this.diariasAlteradas / this.resultado.totalCiclos)*(this.resultado.totalCiclos - this.resultado.cicloAtual);
        system.debug('Multa Permanência Mínima:' + resultado.multaPermanenciaMinima.format());
    }

    protected void calcularCredito() {
        this.resultado.credito = valorDiaria() * this.diariasAlteradas * this.resultado.cicloAtual / this.resultado.totalCiclos;
        system.debug('Crédito:' + resultado.credito.format());
    }

    protected virtual void calcularNovaMensalidadeTotal() {}

    protected void calcularNovoValorTotal() {
        this.resultado.novoValorTotal = this.resultado.novaMensalidade * (this.resultado.totalCiclos - this.resultado.cicloAtual);
        system.debug('Novo Valor Total:' + resultado.novoValorTotal.format());
    }

    protected FaturaVindiCallout.BillResponse consultarFaturas() {
        String assinaturaVindiId = this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c;
        return this.faturaCallOut.consultarFaturasPagas(assinaturaVindiId, this.assinatura.CreatedDate.format().substringBefore(' '));
    }

    protected void verificarPagamentoDaAssinatura(FaturaVindiCallout.BillResponse billResponse) {
        System.debug('Bills response:' + JSON.serialize(billResponse));
        for(FaturaVindiCallout.Bill bill : billResponse.bills) {
            for(FaturaVindiCallout.BillItem billItem : bill.bill_items) {
                System.debug('Bills Item:' + billItem);
                System.debug('IdVindiItemAssinatura__c:' + this.assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
                if(produtoExistente(billItem, this.assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c)) {
                    System.debug('entrou');
                    incrementarCiclosPagos(billItem);
                    // this.fatura.ciclosPagos++;
                    this.fatura.valorPago += Decimal.valueOf(billItem.amount);
                }
            }
        }

        system.debug('Total de faturas pagas:'+ this.fatura.valorPago);
        system.debug('Valor total assinatura:'+ this.assinatura.Valor_Total_Liquido_da_Assinatura__c);
    }

    private void setSaldoDevedor() {
        this.resultado.saldoDevedor = this.assinatura.Valor_Total_Liquido_da_Assinatura__c - this.fatura.valorPago;
        system.debug('Saldo devedor:'+ this.assinatura.UnitPrice_SAP__c);
    }

    protected void calcularSaldoDevedor() {
        verificarPagamentoDaAssinatura(consultarFaturas());
        setSaldoDevedor();
    }

    private void incrementarCiclosPagos(FaturaVindiCallout.BillItem billItem) {
        if(billItem.discount == null) {
            this.fatura.ciclosPagos++;
        }
    }

    protected Boolean produtoExistente(FaturaVindiCallout.BillItem billItem, String idItemQuoteLine) {
        return billItem.product_item.id == idItemQuoteLine;
    }

    protected Decimal valorDiaria() {return this.assinatura.SBQQ__ListPrice__c;}
    protected Decimal valorDiariaMensal() {return valorDiaria() / 12;}
    protected Decimal diariasContratadas() {return this.assinatura.SBQQ__Quantity__c;}

    public class Resultado {

        public Decimal multaNaoCompensatoria {get;set;}
        public Decimal multaPermanenciaMinima {get;set;}
        public Decimal credito {get;set;}
        public Decimal novaMensalidade {get;set;}
        public Decimal novoValorTotal {get;set;}
        public Integer totalCiclos {get; set;}
        public Integer cicloAtual {get; set;}
        
        //específico downgrade e upgrade
        public Decimal novaMensalidadePlanoAtual {get;set;}
        //específico downgrade e upgrade
        
        //específico downgrade
        public Decimal mensalidadePlanoDowngrade {get;set;}
        //específico downgrade
        
        //específico upgrade
        public Decimal mensalidadePlanoUpgrade {get;set;}
        //específico upgrade

        // específico cancelamento
        public Decimal valorPago {get; set;}
        public Decimal ciclosPagos {get; set;}
        public Decimal saldoFinal {get; set;}
        public Integer numAssinaturasAtivas {get; set;}
        public Decimal multaAdesao {get; set;}
        public Decimal debitosPendentes {get; set;}
        public Decimal saldoDevedor {get; set;}
        public List<String> idsMultasEmAberto {get; set;}
        // específico cancelamento

        public Resultado(Integer totalCiclos, Integer cicloAtual) {
            this.totalCiclos = totalCiclos;
            this.cicloAtual = cicloAtual;
        }
    }

    public class Fatura {
        public Integer ciclosPagos = 0;
        public Decimal valorPago = 0;
        public List<String> idsMultasEmAberto = new List<String>();
        public Decimal valorMultas = 0;
        public Decimal multasPagas = 0;
    }
}