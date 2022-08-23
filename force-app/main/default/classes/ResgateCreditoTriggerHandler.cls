public class ResgateCreditoTriggerHandler {
    public List<Resgate_de_Credito__c> newRecordList;

    public ResgateCreditoTriggerHandler() {
        this.newRecordList = new List<Resgate_de_Credito__c>();
    }
    
    public void onAfterInsert() {
        new ResgateCreditoPdfUseCase(newRecordList).executar();
    }
}