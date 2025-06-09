trigger CartaCreditoTrigger on Carta_de_Credito__c (after insert, after update) {
    if(!TriggerSupport.cartaDeCreditoTriggerAtivada()){
        return;
    }

    CartaDeCreditoTriggerHandler handler = new CartaDeCreditoTriggerHandler(Trigger.new, Trigger.oldMap);

    if(Trigger.isAfter) {

        if(Trigger.isInsert) handler.onAfterInsert();
        if(Trigger.isUpdate) handler.onAfterUpdate();
        
    }
}