@isTest
public class LeadRepositoryTest {
    
    private static final String email = 'emailexistente@lead.com';

    @TestSetup 
    static void setup(){
        Lead lead = new Lead();
        lead.Status = LeadPickListsValues.STATUS_ABERTO;
        lead.Email = email;
        lead.FirstName = 'Teste';
        lead.LastName = 'Ultimo nome';
        lead.Company = 'Montreal';
        insert lead;
    }

    @isTest 
    static void obterPorIdTest() {
        List<Lead> leads = new LeadRepository().obterLeadsAbertosParaOEmail(email);
        System.assertEquals(1, leads.size());
        System.assertEquals(email, leads.get(0).Email);
    }

}