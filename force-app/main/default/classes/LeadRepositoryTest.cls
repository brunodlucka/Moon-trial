@isTest
public class LeadRepositoryTest {
    
    private static final String email = 'emailexistente@lead.com';

    @TestSetup 
    static void setup() {
        Lead lead = LeadTestFactory.criar(false);
        lead.Email = email;
        insert lead;

        Lead lead2 = LeadTestFactory.criar(true);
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
    public static void obterTotalDeLeadsEmAbertoPorProprietarioTest() {
        Set<Id> userIds = new Set<Id> { UserInfo.getUserId() };
        Lead leadExistente = LeadTestFactory.obterPrimeiro();

        Test.startTest();
        AggregateResult[] aggResults = new LeadRepository().obterTotalDeLeadsEmAbertoPorProprietario(userIds, leadExistente.Id);
        Test.stopTest();
        
        Assert.isFalse(aggResults.isEmpty());
    }

    @isTest 
    public static void obterTotalDeLeadsEmAbertoSemTarefaFuturaPorProprietarioTest() {
        Set<Id> userIds = new Set<Id> { UserInfo.getUserId() };
        Lead leadExistente = LeadTestFactory.obterPrimeiro();

        Test.startTest();
        AggregateResult[] aggResults = new LeadRepository().obterTotalDeLeadsEmAbertoSemTarefaFuturaPorProprietario(userIds, leadExistente.Id);
        Test.stopTest();
        
        Assert.isFalse(aggResults.isEmpty());
    }
}