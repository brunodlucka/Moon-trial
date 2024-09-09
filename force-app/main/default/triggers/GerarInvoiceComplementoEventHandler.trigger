trigger GerarInvoiceComplementoEventHandler on GerarInvoiceComplementoReserva__e (after insert) {
    for (GerarInvoiceComplementoReserva__e event : Trigger.New) {
        Id resgateId = event.ResgateId__c;     
        if (!Test.isRunningTest()) { GerarParcelaComplementoSAPUseCase.executarAsync(resgateId); } 
    }  
}