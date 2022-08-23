public class CriarClienteSAPUseCase {
    private ClienteSAPCallout calloutSAP;
    private SBQQ__Quote__c quote;
    private Account conta;

    public CriarClienteSAPUseCase(Log log, TokenSAP token, Account conta, SBQQ__Quote__c quote) {
        this.quote = quote;
        this.conta = conta;
        this.calloutSAP = new ClienteSAPCallout(log, token);
    }

    public void iniciar() {
        try{
            if(quote.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO){
                calloutSAP.cadastrar(conta, quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c, quote.SBQQ__Opportunity2__r.Banco__c);
                if(calloutSAP.responseSucesso()){
                    conta.Cliente_Inserido_no_SAP__c = true;
                }
            }
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }
}