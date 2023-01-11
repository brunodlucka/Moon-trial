@istest
public class EnviarCasosParaAtribuicaoUseCaseTest {
	
    @TestSetup
    public static void setup() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);        
    }
    
    @isTest
    public static void casosEnviadosParaAtribuicaoDevemTerSeuOwnerAlteradoTest() {       
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Caso_Trigger__c = true;
        insert checkBoxTrigger;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssuntoRetaguarda(true, direito);
        Test.startTest();
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Test.stopTest();
        caso = TestUtils.obterPrimeiroCasoEncontrado();

        System.assertNotEquals(UserInfo.getUserId(), caso.OwnerId);

    }
    
    @isTest
    public static void casosNaoEnviadosParaAtribuicaoNaoDevemTerSeuOwnerAlteradoTest() {       
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Test.startTest();
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Test.stopTest();
        caso = TestUtils.obterPrimeiroCasoEncontrado();

        System.assertEquals(UserInfo.getUserId(), caso.OwnerId);

    }
}