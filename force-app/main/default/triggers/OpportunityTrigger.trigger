/**
 * @Author: Bruno Pereira
 * @Descrição: Trigger de Disparo das Oportunidades
 * @Data: 04/10/2021
 */
trigger OpportunityTrigger on Opportunity (after update, before update) {

    if(!TriggerSupport.oportunidadeTriggerAtivada()){
        return;
    }

    OpportunityTriggerHandler handler = new OpportunityTriggerHandler();

    handler.oldRecordMap = trigger.oldMap;
    handler.newRecordList = trigger.new;

    if(Trigger.isBefore && Trigger.isUpdate){
        handler.onBeforeUpdate();
    }

    if(Trigger.isAfter && Trigger.isUpdate){
        handler.onAfterUpdate();
    }
}