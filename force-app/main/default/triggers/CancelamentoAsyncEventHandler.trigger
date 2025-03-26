trigger CancelamentoAsyncEventHandler on CancelamentoAsync__e (after insert) {
    Set<Id> assinaturaIds = new Set<Id>();
    Id casoId;

    for (CancelamentoAsync__e event : Trigger.New) {
        assinaturaIds.add(event.AssinaturaId__c);
        
        if (casoId == null) casoId = event.CasoId__c;
    }

    if (!assinaturaIds.isEmpty() && casoId != null) {
        if (!Test.isRunningTest()) CancelarAssinaturasAsyncUseCase.executarAsync(assinaturaIds, casoId);
    }
}