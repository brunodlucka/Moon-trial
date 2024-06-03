/**
 * Trigger handler do objeto de Lead. 
 * Autor: Leonardo Barão
 * Data: 21/05/2024
 */
public class LeadTriggerHandler {
    public Map<Id, Lead> oldRecordMap;
    public List<Lead> newRecordList;

    public LeadTriggerHandler() {
        this.oldRecordMap = new Map<Id, Lead>();
        this.newRecordList = new List<Lead>();
    }

    public void onAfterUpsert() {
        new DistribuirLeadsAutomaticoUseCase(this.oldRecordMap, this.newRecordList).executar();
    }
}