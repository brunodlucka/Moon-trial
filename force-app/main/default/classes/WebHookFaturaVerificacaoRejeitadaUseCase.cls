public class WebHookFaturaVerificacaoRejeitadaUseCase implements IWebHookActionUseCase {
    public static final String PENDENTE = 'pending';
    public static final String REJEITADA = 'rejected';
    OpportunityRepository opportunityRepo;
    Log log;

    public WebHookFaturaVerificacaoRejeitadaUseCase() {
        this.log = new Log();
        this.opportunityRepo = new OpportunityRepository();
    }

    public void execute(WebHookData webHookdata) {
        WebHookCobrancaRejeitadaUseCase.Data data = (WebHookCobrancaRejeitadaUseCase.Data)JSON.deserialize(WebHookData.event.data, WebHookCobrancaRejeitadaUseCase.Data.class);
        log.add(LogTipo.WEBHOOK_COBRANCA_REJEITADA, JSON.serialize(data), null, '');

        Opportunity opportunity = this.opportunityRepo.obterPor(data.charge.bill.id, data.charge.bill.code);
        if(opportunity != null) {
            this.log.setCotacao(opportunity.SBQQ__PrimaryQuote__c);
            if (data.charge.status == PENDENTE && data.charge.last_transaction.status == REJEITADA) { 
                opportunity.StageName = OpportunityPickListsValues.PENDENTE;
                opportunity.Tipo_de_Pendencia__c = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
                opportunity.IdVindiFatura__c = null;
                opportunity.Epoch_Vindi_Fatura__c = null;
                opportunity.Bypass_Validacao__c = true;
                opportunity.Retorno_Vindi__c = data.charge.last_transaction.gateway_message;
                this.opportunityRepo.atualizar(opportunity);
            }
        }
        log.salvar();
    }
}