trigger UpgradeAsyncEventHandler on UpgradeAsync__e (after insert) {
    for (UpgradeAsync__e event : Trigger.New) {
        Id assinaturaAtualId = event.AssinaturaAtual__c;
        Id assinaturaNovaId = event.AssinaturaNova__c;
        Id casoId = event.Caso__c;

        if (assinaturaAtualId != null && assinaturaNovaId != null && casoId != null)
            if (!Test.isRunningTest()) FinalizarUpgradePlanoUseCase.executarAsync(assinaturaAtualId, assinaturaNovaId, casoId);
    }  
}