trigger ResgateCreditoTrigger on Resgate_de_Credito__c (after insert, before insert) {

    if(!TriggerSupport.resgateDeCreditoTriggerAtivada()){
        return;
    }

    ResgateCreditoTriggerHandler handler = new ResgateCreditoTriggerHandler();
    handler.newRecordList = trigger.new;

    if(Trigger.isAfter && Trigger.isInsert){
        handler.onAfterInsert();
    }

    if (Trigger.isBefore && Trigger.isInsert) {
        handler.onBeforeInsert();
    }
}