/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo dos Contratos
 * @Data: 04/01/2022
 */
trigger ContractTrigger on Contract (after insert, after update) {
    if(!TriggerSupport.contratoTriggerAtivada()){
        return;
    }

    ContractTriggerHandler handler = new ContractTriggerHandler();
    handler.newRecordList = Trigger.new;
    handler.oldRecordMap = Trigger.oldMap;

    if(Trigger.isAfter && Trigger.IsInsert) {
        handler.onAfterInsert();
    }else if(Trigger.isAfter && Trigger.isUpdate) {
        handler.onAfterUpdate();
    }
}