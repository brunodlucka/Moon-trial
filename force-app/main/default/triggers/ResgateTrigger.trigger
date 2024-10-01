/**
 * @Author: Gabriel Oliveira
 * @Descrição: Trigger do objeto Resgate
 * @Data: 01/02/2022
 */

trigger ResgateTrigger on Resgate__c (before update, after update, after insert) {

    if(!TriggerSupport.resgateTriggerAtivada()){
        return;
    }

    ResgateTriggerHandler handler = new ResgateTriggerHandler();
    handler.oldRecordMap = trigger.oldMap;
    handler.newRecordList = trigger.new;

    if(Trigger.isAfter && Trigger.isUpdate){
        handler.onAfterUpdate();
    }

    if(Trigger.isBefore && Trigger.isUpdate){
        handler.onBeforeUpdate();
    }

    if(Trigger.isAfter && Trigger.isInsert){
        handler.onAfterInsert();
    }
}