trigger CartaCreditoTrigger on Carta_de_Credito__c (after insert) {
    if(!TriggerSupport.cartaDeCreditoTriggerAtivada()){
        return;
    }

    CartaDeCreditoTriggerHandler handler = new CartaDeCreditoTriggerHandler();

    if(Trigger.isAfter) {
        if (Trigger.isInsert) {
            handler.onAfterInsert(Trigger.new, Trigger.newMap);
        }
    }
}