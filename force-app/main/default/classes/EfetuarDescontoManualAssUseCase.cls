public class EfetuarDescontoManualAssUseCase {
	Parametros parametros;
    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallout;
    SubscriptionRepository subRepo;
    SBQQ__Subscription__c assinatura;
    Log log = new Log();
    
    public EfetuarDescontoManualAssUseCase(Parametros parametros) {
    	this.parametros = parametros;    
        this.descontoAssinaturaVindiCallout = new DescontoAssinaturaVindiCallout(this.log);
        this.subRepo = new SubscriptionRepository();
    }
    
    public void iniciar() {
        this.assinatura = this.subRepo.obterPorId(this.parametros.IdAssinatura);        
        efetuarDescontoNaVindi(montarCorpoRequisicaoVindi());
        
        this.log.salvar();
    }
    
    private DescontoAssinaturaVindiCallout.Discount  montarCorpoRequisicaoVindi() {
        DescontoAssinaturaVindiCallout.Discount discount = new DescontoAssinaturaVindiCallout.Discount();
        String productItemId = this.assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        
        discount.product_item_id = Integer.valueOf(productItemId);
        discount.discount_type = 'amount';
        discount.amount = obterAmount();
        discount.cycles = this.parametros.ciclosDescontados;
        return discount;
    }
    
    private Decimal obterAmount() {
    	Decimal amount;
        Decimal descontoRateadoPorCiclo = (this.parametros.valorCartaCredito / this.parametros.ciclosDescontados).setScale(2);
        if(descontoRateadoPorCiclo <= this.parametros.valorProximaMensalidade){
            amount = descontoRateadoPorCiclo;
        }else {
            amount = this.parametros.valorProximaMensalidade;
        }
        return amount;
    }
    
    
    private void efetuarDescontoNaVindi(DescontoAssinaturaVindiCallout.Discount discount) {
        this.descontoAssinaturaVindiCallout.adicionarDescontoNaAssinatura(discount);
    }
    
    public class Parametros {
        public String IdAssinatura;
        public Decimal valorCartaCredito;
        public Decimal valorProximaMensalidade;
        public Integer ciclosDescontados;
    }
}