trigger TaskTrigger on Task (before insert) {
    TaskTriggerHandler handler = new TaskTriggerHandler();
    handler.oldRecordMap = Trigger.oldMap;
    handler.newRecordList = Trigger.new;

    if (Trigger.isBefore && Trigger.isInsert) {
        handler.onBeforeInsert();
    }
}