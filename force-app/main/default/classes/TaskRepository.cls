public class TaskRepository extends AbstractRepository {
    public Set<Id> obterLeadsComTarefasFuturas(Set<Id> leadIds) {
        Set<Id> leadsComTarefasFuturas = new Map<Id, AggregateResult>([
            SELECT WhoId Id FROM Task
            WHERE WhoId IN :leadIds
            AND DataVencimento__c > TODAY
            AND Status = 'Open'
            GROUP BY WhoId
        ]).keySet();                

        return leadsComTarefasFuturas;
    }

    public List<Task> obterTasksPorLeadIds(Set<Id> leadIds){
        return [SELECT Id, WhoId, OwnerId FROM Task WHERE WhoId IN :leadIds];
    }
}