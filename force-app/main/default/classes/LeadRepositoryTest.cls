@isTest
public class LeadRepositoryTest {
    
    private static final String email = 'emailexistente@lead.com';

    @TestSetup 
    static void setup() {
        Lead lead = LeadTestFactory.criar(false);
        lead.Email = email;
        insert lead;
    }

    @isTest 
    public static void obterLeadsAbertosParaOEmailTest() {
        Test.startTest();
        List<Lead> leads = new LeadRepository().obterLeadsAbertosParaOEmail(email);
        Test.stopTest();
        
        System.assertEquals(1, leads.size());
        System.assertEquals(email, leads.get(0).Email);
    }

    @isTest 
    public static void obterLeadsEmAbertoPorProprietarioDesprezandoLeadIdDaTriggerTest() {
        Set<Id> userIds = new Set<Id> { UserInfo.getUserId() };
        Lead leadExistente = LeadTestFactory.obterPrimeiro();

        Test.startTest();
        AggregateResult[] aggResults = new LeadRepository().obterLeadsEmAbertoPorProprietario(userIds, leadExistente.Id);
        Test.stopTest();
        
        System.assert(aggResults.isEmpty());
    }
}