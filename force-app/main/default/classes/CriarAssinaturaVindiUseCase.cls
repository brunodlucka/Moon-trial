public class CriarAssinaturaVindiUseCase {
    private AssinaturaVindiCallout assinaturaCallout;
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
        this.contratoPaiRepo = new ContratoPaiRepository();
    }

    public AssinaturaVindiCallout.SubscriptionResponse iniciar() {
        this.subscriptionResponse = assinaturaCallout.cadastrar(this.quote, this.conta);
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
}