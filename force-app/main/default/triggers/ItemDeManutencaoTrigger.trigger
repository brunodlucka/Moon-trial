/**
 * Trigger do objeto de Item de manutenção. 
 * Autor: Leonardo Barão
 * Data: 27/06/2023
 */
trigger ItemDeManutencaoTrigger on Item_de_manutencao__c (after insert, after update) {
    ItemDeManutencaoTriggerHandler handler = new ItemDeManutencaoTriggerHandler();

    handler.newRecordList = Trigger.new;
    handler.oldRecordMap = Trigger.oldMap;

    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        handler.onAfterUpsert();
    }
}