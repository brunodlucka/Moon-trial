public class TaskRepository extends AbstractRepository {
    public List<AggregateResult> obterQtdDeTarefasFuturasDeLeadPorProprietario(Set<Id> userIds) {
        return [SELECT 
                    OwnerId,
                    COUNT(Id) Total
                FROM Task
                WHERE DataVencimento__c > TODAY
                AND LeadVinculado__c = true
                AND OwnerId IN: userIds
                AND Status = 'Open'
                GROUP BY OwnerId];
    }
}