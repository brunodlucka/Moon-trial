/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Contas
 * @Data: 01/11/2021
 */
trigger AccountTrigger on Account (after update, before update) {

    if(!TriggerSupport.contaTriggerAtivada()){
        return;
    }

    AccountTriggerHandler handler = new AccountTriggerHandler();
    handler.oldRecordMap = trigger.oldMap;
    handler.newRecordList = trigger.new;

    if(Trigger.isAfter && Trigger.isUpdate){
        handler.onAfterUpdate();
    }

    if(Trigger.isBefore && Trigger.isUpdate){
        handler.onBeforeUpdate();
    }
}