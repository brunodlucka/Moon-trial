trigger Subscription_Integration_Handler on Subscription_Integration_Event__e (after insert) {
    for(Subscription_Integration_Event__e event : Trigger.New) {
        if(event.ContractId__c != null) {
            EfetuarProcessosContratoCriadoUseCase.iniciar(event.ContractId__c);
        }
        if(event.SubscriptionId__c != null) {
            InsereValorLiquidoContabilUseCase.atualizarSubscription(event.SubscriptionId__c);
        }
    }
}