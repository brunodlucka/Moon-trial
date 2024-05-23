/**
 * Trigger do objeto de Lead. 
 * Autor: Leonardo Barão
 * Data: 21/05/2024
 */
trigger LeadTrigger on Lead (after insert, after update) {
    LeadTriggerHandler handler = new LeadTriggerHandler();

    handler.newRecordList = Trigger.new;
    handler.oldRecordMap = Trigger.oldMap;

    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        handler.onAfterUpsert();
    }
}