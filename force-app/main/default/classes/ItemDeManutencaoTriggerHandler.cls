/**
 * Trigger handler do objeto de Item de manutenção. 
 * Autor: Leonardo Barão
 * Data: 27/06/2023
 */
public class ItemDeManutencaoTriggerHandler {
    public Map<Id, Item_de_manutencao__c> oldRecordMap;
    public List<Item_de_manutencao__c> newRecordList;

    public ItemDeManutencaoTriggerHandler() {
        this.oldRecordMap = new Map<Id, Item_de_manutencao__c>();
        this.newRecordList = new List<Item_de_manutencao__c>();
    }

    public void onAfterUpsert() { 
        new AplicarDescontoAssinaturaUseCase(this.oldRecordMap, this.newRecordList).executar();
    }
}