trigger SBQQSubscriptionTrigger on SBQQ__Subscription__c (after insert, before update) {

    if(!TriggerSupport.SBQQSubscriptionTriggerAtivada()){
        return;
    }

    SBQQSubscriptionTriggerHandler handler = new SBQQSubscriptionTriggerHandler();

    handler.oldRecordMap = trigger.oldMap;
    handler.newRecordList = trigger.new;
    
    if(Trigger.isAfter && Trigger.isInsert) {
    	handler.onAfterInsert();    
    }

    if(Trigger.isBefore && Trigger.isUpdate){
        System.debug('entrou');
        handler.onBeforeUpdate();
    }
}