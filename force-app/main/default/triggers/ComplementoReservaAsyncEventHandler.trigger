trigger ComplementoReservaAsyncEventHandler on ComplementoReservaAsync__e (after insert) {
    for (ComplementoReservaAsync__e event : Trigger.New) {
        Id resgateId = event.ResgateId__c;    
        Id cartaDeCreditoId = event.CartaDeCreditoId__c;
        Decimal valorPagoComplemento = event.ValorPagoComplemento__c; 

        // integração do complemento no cancelamento da reserva
        if (cartaDeCreditoId != null) {
            if (!Test.isRunningTest()) CartaCreditoComplementoSAPUseCase.executarAsync(resgateId, cartaDeCreditoId);
        } 
        // integração do complemento quando ocorre notificação de pagamento recebido
        else if (valorPagoComplemento != null) {
            if (!Test.isRunningTest()) ComplementoPagoSAPUseCase.executarAsync(resgateId, valorPagoComplemento);
        }
        // integração do complemento na marcação da reserva
        else if (cartaDeCreditoId == null && valorPagoComplemento == null) {
            if (!Test.isRunningTest()) CriarComplementoVindiUseCase.executarAsync(resgateId);
            if (!Test.isRunningTest()) GerarParcelaComplementoSAPUseCase.executarAsync(resgateId);  
        }
    }  
}