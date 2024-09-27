trigger ComplementoReservaAsyncEventHandler on ComplementoReservaAsync__e (after insert) {
    for (ComplementoReservaAsync__e event : Trigger.New) {
        Id resgateId = event.ResgateId__c;    
        Id cartaDeCreditoId = event.CartaDeCreditoId__c;

        // integração do complemento no cancelamento da reserva
        if (cartaDeCreditoId != null) {
            if (!Test.isRunningTest()) CancelarComplementoSAPUseCase.executarAsync(resgateId, cartaDeCreditoId);
        } else if (event.PossuiComplemento__c) {
            if (!Test.isRunningTest()) CancelarComplementoSAPUseCase.executarAsync(resgateId, null);
        }
        // integração do complemento na marcação da reserva
        else {
            if (!Test.isRunningTest()) CriarComplementoVindiUseCase.executarAsync(resgateId);
            if (!Test.isRunningTest()) GerarParcelaComplementoSAPUseCase.executarAsync(resgateId);  
        }
    }  
}