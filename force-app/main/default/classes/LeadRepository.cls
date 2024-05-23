public class LeadRepository extends AbstractRepository {
    

    public List<Lead> obterLeadsAbertosParaOEmail(String email){
        List<Lead> leads = [SELECT 
                            Id, 
                            Name, 
                            Email, 
                            Status,
                            Proprietario_do_Lead__c,
                            Motivo_do_Insucesso__c
                        FROM Lead 
                        WHERE 
                            Email =: email
                            and Status !=: LeadPickListsValues.STATUS_FECHADO_CONVERTIDO];
        return leads;
    }

    public AggregateResult[] obterLeadsEmAbertoPorProprietario(Set<Id> userIds, Id leadId) {
        String[] statusFechado = new String[] { LeadPickListsValues.STATUS_FECHADO_CONVERTIDO, LeadPickListsValues.STATUS_FECHADO_NAO_CONVERTIDO };

        return [SELECT
                    OwnerId,
                    COUNT(Id) Total,
                    MIN(CreatedDate) DataLeadMaisAntigo
                FROM Lead 
                WHERE Status NOT IN: statusFechado
                AND OwnerId IN: userIds
                AND Id !=: leadId
                GROUP BY OwnerId];
    }
}