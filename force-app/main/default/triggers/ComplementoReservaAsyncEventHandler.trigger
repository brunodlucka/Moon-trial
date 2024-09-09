trigger ComplementoReservaAsyncEventHandler on ComplementoReservaAsync__e (after insert) {
    for (ComplementoReservaAsync__e event : Trigger.New) {
        Id resgateId = event.ResgateId__c;     

        // integra complemento na Vindi
        if (!Test.isRunningTest()) CriarComplementoVindiUseCase.executarAsync(resgateId);
            
        // integra complemento no SAP
        if (!Test.isRunningTest()) GerarParcelaComplementoSAPUseCase.executarAsync(resgateId);         
    }  
}