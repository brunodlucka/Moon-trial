/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Cotações para alterar
 *             status da Oportunidade Relacionada.
 * @Data: 13/12/2021
 */
trigger SBQQQuoteTrigger on SBQQ__Quote__c (before insert, before update, after update) {
    if (!TriggerSupport.SBQQQuoteTriggerAtivada()) {
        return;
    }

    SBQQQuoteTriggerHandler handler = new SBQQQuoteTriggerHandler();
    handler.newRecordList = Trigger.new;
    handler.oldRecordMap = Trigger.oldMap;

    if (Trigger.isAfter && Trigger.isUpdate) {
        handler.onAfterUpdate();
    }

    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        handler.onBeforeUpsert();
    }
}