public class WebhookFaturaPagaTaxaVerificacao implements IWebhookFaturaPaga{
    private static final String PAID = 'paid';
    private OpportunityRepository opportunityRepo;
    private OpportunityCallOut oppCallOut;
    Log log;

    public WebhookFaturaPagaTaxaVerificacao(){
        this.log = new Log();
        this.oppCallOut = new OpportunityCallOut(this.log);
        this.opportunityRepo = new OpportunityRepository();
    }

    public void execute(WebHookFaturaPagaUseCase.Data data) {
        Opportunity opportunity = this.opportunityRepo.obterPor(data.bill.id, data.bill.code);

        if(opportunity != null && opportunity.StageName == OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS) {
            if(data.bill.status == PAID) {
                Opportunity oppPayload = new Opportunity(StageName = OpportunityPickListsValues.FECHADOGANHO, SBQQ__Contracted__c = true, Bypass_Validacao__c = true);
                this.oppCallOut.atualizar(oppPayload, opportunity.Id);
                this.log.add(LogTipo.WEBHOOK_FATURA_PAGA, JSON.serialize(data), '');
            }
            this.log.setCotacao(opportunity.SBQQ__PrimaryQuote__c);
            this.log.salvar();
        }
    }
}