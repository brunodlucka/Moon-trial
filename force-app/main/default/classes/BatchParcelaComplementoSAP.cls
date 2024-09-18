global class BatchParcelaComplementoSAP implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {
    global void execute(SchedulableContext sc) {
        // manter batch size 1 para esse processo
        Database.executeBatch(this, 1);
    }

    global List<Resgate__c> start(Database.BatchableContext bc) {
        List<Resgate__c> resgates = new ResgateRepository().obterResgatesComComplementoParaIntegracaoComSAP();
        return resgates;
    }

    global void execute(Database.BatchableContext bc, List<Resgate__c> resgates) {
        try {
            if (!resgates.isEmpty()) new GerarParcelaComplementoSAPUseCase.GerarParcelaComplementoSAP(resgates[0].Id).executar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    global void finish(Database.BatchableContext bc) { }
}