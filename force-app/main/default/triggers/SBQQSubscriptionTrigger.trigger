trigger SBQQSubscriptionTrigger on SBQQ__Subscription__c (before update) {

    if(!TriggerSupport.SBQQSubscriptionTriggerAtivada()){
        return;
    }

    SBQQSubscriptionTriggerHandler handler = new SBQQSubscriptionTriggerHandler();

    handler.oldRecordMap = trigger.oldMap;
    handler.newRecordList = trigger.new;
    
    if(Trigger.isBefore && Trigger.isUpdate){
        System.debug('entrou');
        handler.onBeforeUpdate();
    }
}