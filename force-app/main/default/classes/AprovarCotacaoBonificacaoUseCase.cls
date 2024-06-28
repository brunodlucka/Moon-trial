public class AprovarCotacaoBonificacaoUseCase {
    public Map<Id, SBQQ__Quote__c> oldRecordMap;
    public List<SBQQ__Quote__c> newRecordList;
    public List<Opportunity> oportunidadesParaAtualizar;
    private OpportunityRepository opportunityRepo;

    public AprovarCotacaoBonificacaoUseCase(Map<Id, SBQQ__Quote__c> oldRecordMap, List<SBQQ__Quote__c> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
        this.opportunityRepo = new OpportunityRepository();
        this.oportunidadesParaAtualizar = new List<Opportunity>();
    }

    public void executar() {
        for (SBQQ__Quote__c quote : newRecordList) {
            if (precisaAprovarCotacaoDeBonificacao(quote)) {
                publicarEventoAprovarCotacao(quote.Id);
                continue;
            }

            if (aprovouCotacaoDeBonificacao(quote)) {
                oportunidadesParaAtualizar.add(ganharOportunidade(quote));
            }
        }

        try {
            if(oportunidadesParaAtualizar.size() > 0) {
                this.opportunityRepo.atualizar(oportunidadesParaAtualizar);
            }
        }catch(Exception e) {
            new Log().excecao(e);
        }
    }

    private Boolean precisaAprovarCotacaoDeBonificacao(SBQQ__Quote__c quote) {
        return quote.SBQQ__Status__c == QuotePickListsValues.DRAFT
            && quote.SBQQ__Type__c == QuotePickListsValues.ADICAO_DE_DIARIAS
            && quote.SBQQ__ListAmount__c > 0 
            && quote.SBQQ__NetAmount__c == 0
            && quote.SBQQ__AverageCustomerDiscount__c == 100;
    }

    private void publicarEventoAprovarCotacao(Id cotacaoId) {
        Aprovar_cotacao_Event__e event = new Aprovar_cotacao_Event__e();
        event.Cotacao_ID__c = cotacaoId;
        EventBus.publish(event);
    }

    private Boolean aprovouCotacaoDeBonificacao(SBQQ__Quote__c quote) {
        return quote.SBQQ__Status__c == QuotePickListsValues.APROVADA 
            && quote.SBQQ__Type__c == QuotePickListsValues.ADICAO_DE_DIARIAS
            && quote.SBQQ__ListAmount__c > 0 
            && quote.SBQQ__NetAmount__c == 0
            && quote.SBQQ__AverageCustomerDiscount__c == 100
            && this.oldRecordMap.get(quote.Id).SBQQ__Status__c == QuotePickListsValues.DRAFT;
    }

    private Opportunity ganharOportunidade(SBQQ__Quote__c quote) {

        Opportunity oportunidade = new Opportunity();
        oportunidade.Id = quote.SBQQ__Opportunity2__c;
        oportunidade.Amount = quote.SBQQ__NetAmount__c;
        oportunidade.Bypass_Validacao__c = true;
        oportunidade.StageName = OpportunityPickListsValues.FECHADOGANHO;
        oportunidade.Parecer_do_Analista__c = OpportunityPickListsValues.APROVADO;
        oportunidade.SBQQ__Contracted__c = true;

        return oportunidade;
    }
}