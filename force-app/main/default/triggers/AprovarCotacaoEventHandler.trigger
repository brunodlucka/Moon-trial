trigger AprovarCotacaoEventHandler on Aprovar_cotacao_Event__e (after insert) {

    List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>();

    try {

        Map<Id,Boolean> cotacaoTratadaMap = new Map<Id,Boolean>();

        for (Aprovar_cotacao_Event__e event : Trigger.New) {

            Id cotacaoId = event.Cotacao_ID__c;

            if(!cotacaoTratadaMap.containsKey(cotacaoId)){
                SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
                cotacao.Id = cotacaoId;
                cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;
                cotacoes.add(cotacao);

                cotacaoTratadaMap.put(cotacaoId, true);
            }
                   
        }
        if(cotacoes.size() > 0) update cotacoes;
    } catch (Exception ex) {
        new Log().excecao(ex);
    }

    
}