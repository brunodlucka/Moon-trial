trigger ResgateCreditoTrigger on Resgate_de_Credito__c (after insert) {

    if(!TriggerSupport.resgateDeCreditoTriggerAtivada()){
        return;
    }

    ResgateCreditoTriggerHandler handler = new ResgateCreditoTriggerHandler();
    handler.newRecordList = trigger.new;

    if(Trigger.isAfter && Trigger.isInsert){
        handler.onAfterInsert();
    }
}