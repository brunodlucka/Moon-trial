@isTest
public class EntitlementRepositoryTest {
    public static final String SLA_INEXISTENTE = 'inexistente';
	
    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Entitlement direito = new Entitlement();
        direito.AccountId = conta.Id;
        direito.Name = 'SLA 10 dias';
        direito.Type = 'Suporte telefônico';
        insert direito;
    }
    
    @isTest
    static void obterPorNome() {
        Entitlement direitoId = [SELECT ID, Name FROM Entitlement];
        Test.startTest();
        Entitlement direito = new EntitlementRepository().obterPor(direitoId.Name);
        Test.stopTest();
        
        System.assert(direito != null);
    }
    
    @isTest
    static void obterPorNome_FAIL() {
        
        Test.startTest();
        Entitlement direito = new EntitlementRepository().obterPor(SLA_INEXISTENTE);
        Test.stopTest();
        
        System.assert(direito == null);
    }
}