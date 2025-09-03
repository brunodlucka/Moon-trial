trigger LogTrigger on Log__c (before insert) {

    LogTriggerHandler handler = new LogTriggerHandler();
    handler.oldRecordMap = trigger.oldMap;
    handler.newRecordList = trigger.new;

    // Por enquanto temos apenas o Before Insert, mas deixei com esa condição para seguirmos o padrão caso seja necessário novas evoluções incluindo outros eventos.
    if(Trigger.isBefore && Trigger.isInsert){
        handler.onBeforeInsert();
    }
}