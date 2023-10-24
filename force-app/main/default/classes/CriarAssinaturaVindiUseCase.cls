public class CriarAssinaturaVindiUseCase {
    private AssinaturaVindiCallout assinaturaCallout;
    private CobrancaVindiCallout cobrancaCallout;
    private Account conta;
    private SBQQ__Quote__c quote;
	private AssinaturaVindiCallout.SubscriptionResponse subscriptionResponse;
   	private ContratoPaiRepository contratoPaiRepo;
    private List<SBQQ__QuoteLine__c> linhas;

    public CriarAssinaturaVindiUseCase(Log log, Account conta, SBQQ__Quote__c quote, List<SBQQ__QuoteLine__c> linhas) {
        this.linhas = linhas;
        this.quote = quote;
        this.conta = conta;
        this.assinaturaCallout = new AssinaturaVindiCallout(log);
        this.cobrancaCallout = new CobrancaVindiCallout(log);
        this.contratoPaiRepo = new ContratoPaiRepository();
    }

    public AssinaturaVindiCallout.SubscriptionResponse iniciar() {
        this.subscriptionResponse = assinaturaCallout.cadastrar(this.quote, this.conta);
        reemitirCobrancaCartaoDeCreditoAnual();
        return subscriptionResponse;
    }
    
    public void vincularItemAssinaturaVindiALinhaCotacao() {                
        for(AssinaturaVindiCallout.ProductItem item : this.subscriptionResponse.subscription.product_items) {
            for(SBQQ__QuoteLine__c linha : linhas) {
                if(linha.SBQQ__Product__r.IdVindi__c == item.product.id) {
                    if(item.discounts.size() > 0) {
                        linha.IdVindiItemAssinatura__c = String.valueOf(item.id);
                        linha.IdVindiItemAssinaturaDesconto__c = String.valueof(item.discounts[0].id);
                    } else {
                        linha.IdVindiItemAssinatura__c = String.valueOf(item.id);
                    }
                }
            }
        }
    }

    public void vincularAssinaturaVindiAConta() {
        this.conta.Type = AccountPickListsValues.CLIENTE;
        this.conta.Data_de_Ativacao__c = Date.today();
        this.conta.Id_Assinatura_Vindi__c = String.valueOf(this.subscriptionResponse.subscription.id);
    }
    
    public void setDataVencimentoDebito() {
        if(quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c == OpportunityPickListsValues.DEBITO_CONTA) {
       		Contrato_Pai__c contratoPai = this.contratoPaiRepo.obterPor(this.conta.Id);
            if(contratoPai != null) {
            	contratoPai.Data_Vencimento__c = Date.valueOf(this.subscriptionResponse.subscription.start_at);
            	this.contratoPaiRepo.atualizar(contratoPai);    
            }
       }
    }

    public void reemitirCobrancaCartaoDeCreditoAnual() {
        if (this.subscriptionResponse.criouAssinaturaComSucesso()) {
            if (this.quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c == OpportunityPickListsValues.CARTAO_CREDITO && 
                this.quote.Recorrencia__c == OpportunityPickListsValues.ANUAL_CARTAO_CREDITO) {
                    CobrancaVindiCallout.Charge charge = new CobrancaVindiCallout.Charge();
                    charge.payment_method_code = VindiUtils.CARTAO_CREDITO_CODE;
                    charge.installments = Integer.valueOf(this.quote.Parcelamento__c);
                    String idChargeRetornado = String.valueOf(this.subscriptionResponse?.bill?.charges[0]?.id);
                    this.cobrancaCallout.reemitirCobranca(charge, idChargeRetornado);
            }
        }
    }
}