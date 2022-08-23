trigger SinonimoTrigger on Sinonimo__c (before delete, before insert) {

    if(!TriggerSupport.sinonimoTriggerAtivada()){
        return;
    }

    SinonimoTriggerHandler handler = new SinonimoTriggerHandler();
    handler.oldRecordMap = Trigger.oldMap;
    handler.newRecordList = Trigger.new;
    handler.oldRecordList = Trigger.old;

    if (Trigger.isDelete) {
        handler.onBeforeDelete();
    }

    if(Trigger.isBefore && Trigger.isInsert) {
        handler.onBeforeCreate();
    }
}