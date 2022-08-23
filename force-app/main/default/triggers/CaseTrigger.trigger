/**
 * @Author: John lima
 * @Descrição: Trigger de Disparo dos Casos.
 * @Data: 23/02/2022
 */
trigger CaseTrigger on Case (after insert, after update) {
   	
	if(!TriggerSupport.casoTriggerAtivada()){
        return;
    }
    
    CaseTriggerHandler handler = new CaseTriggerHandler();
    handler.newRecordList = Trigger.New;
    handler.oldRecordMap = trigger.oldMap;
    
    if(Trigger.isAfter && Trigger.isInsert) {
    	handler.onAfterInsert();    
    }
    
    if(Trigger.isAfter && Trigger.isUpdate){
        handler.onAfterUpdate();
    }
}