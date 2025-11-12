trigger AprovarCotacaoEventHandler on Aprovar_cotacao_Event__e (after insert) {

    List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>();

    for (Aprovar_cotacao_Event__e event : Trigger.New) {

        Id cotacaoId = event.Cotacao_ID__c;

        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
        cotacao.Id = cotacaoId;
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        cotacoes.add(cotacao);        
    }
    update cotacoes;
}