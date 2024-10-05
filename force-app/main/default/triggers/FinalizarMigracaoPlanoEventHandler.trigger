trigger FinalizarMigracaoPlanoEventHandler on FinalizarMigracaoPlano__e (after insert) {
    for (FinalizarMigracaoPlano__e event : Trigger.New) {
        Id assinaturaAtualId = event.AssinaturaAtual__c;    
        Id assinaturaNovaId = event.AssinaturaNova__c;
        Id casoId = event.Caso__c;

        if (!Test.isRunningTest()) FinalizarMigracaoPlanoUseCase.executarAsync(assinaturaAtualId, assinaturaNovaId, casoId);
    }  
}