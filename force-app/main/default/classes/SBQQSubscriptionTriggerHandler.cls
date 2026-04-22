public class SBQQSubscriptionTriggerHandler {
    public Map<Id, SBQQ__Subscription__c> oldRecordMap;
    public List<SBQQ__Subscription__c> newRecordList;

    public SBQQSubscriptionTriggerHandler(){
        this.oldRecordMap = new Map<Id, SBQQ__Subscription__c>();
        this.newRecordList = new List<SBQQ__Subscription__c>();
    }

    public void onBeforeUpdate() {
        new AjustesPosCancelamentoUseCase(newRecordList,oldRecordMap).iniciar();
    }

    public void onBeforeInsert() {
        new OrquestradorDiariasFuturasUseCase(newRecordList);
    }

    public void onAfterInsert() {
        new OrquestradorDiariasFuturasUseCase(newRecordList,oldRecordMap).iniciar();
    }
}