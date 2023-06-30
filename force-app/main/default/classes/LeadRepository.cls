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

}