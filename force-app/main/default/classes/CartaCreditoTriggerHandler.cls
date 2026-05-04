public class CartaCreditoTriggerHandler {
    public List<Carta_de_Credito__c> newRecordList;
    public Map<Id, Carta_de_Credito__c> newRecordMap;

    public CartaCreditoTriggerHandler() {
        this.newRecordMap = new Map<Id, Carta_de_Credito__c>();
        this.newRecordList = new List<Carta_de_Credito__c>();
    }
    
    public void onAfterInsert() {
        new CartaCreditoPdfUseCase(newRecordMap).executar();
    }
}