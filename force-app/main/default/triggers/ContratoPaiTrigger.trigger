/**
 * @Author: David Ferreira
 * @Descrição: Trigger de Disparo do Contrato Pai
 * @Data: 03/12/2021
 */
trigger ContratoPaiTrigger on Contrato_Pai__c (after update) {

    if(!TriggerSupport.contratoPaiTriggerAtivada()){
        return;
    }

    ContratoPaiTriggerHandler handler = new ContratoPaiTriggerHandler();
    handler.oldRecordMap = trigger.oldMap;
    handler.newRecordList = trigger.new;

    if(Trigger.isAfter && Trigger.isUpdate){
        handler.onAfterUpdate();
    }

}