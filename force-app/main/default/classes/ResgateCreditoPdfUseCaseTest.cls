@isTest
public class ResgateCreditoPdfUseCaseTest {
    @TestSetup
    static void criarDados(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, 100.0);
        insert carta;
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);
        Item_de_resgate__c item = TestUtils.criarItemDeResgate(true, resgate);
        
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Resgate_de_Credito_Trigger__c = true;
        insert tf;
    }

    @isTest
    static void executar_Sucesso_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUTils.obterPrimeiroResgateEncontrado();
        Carta_de_Credito__c carta = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        System.debug('conta>' + conta);
        System.debug('resgate>' + resgate);
        System.debug('carta>' + carta);
        
        Test.startTest();
        Resgate_de_Credito__c resgateCredito = TestUtils.criarResgateDeCredito(resgate, carta, conta, 100.00, true);
        Test.getEventBus().deliver();
        Test.stopTest();

        System.debug('LOG ERRO >>>> ' + [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO]);
        
		System.debug('resgate Credito>' + resgateCredito);
        List<ContentDocumentLink> conDocLinkList = [SELECT Id,ContentDocumentId,LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId =: resgateCredito.Id];
        
        System.assertEquals(1, conDocLinkList.size());
    }

	@isTest
    static void executar_Fail_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUTils.obterPrimeiroResgateEncontrado();
        Carta_de_Credito__c carta = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        
        TriggerFlow__c tf = [SELECT ID FROM TriggerFlow__c LIMIT 1];
        delete tf;
        
        Test.startTest();
        Resgate_de_Credito__c resgateCredito = TestUtils.criarResgateDeCredito(resgate, carta, conta, 100.00, true);
        Test.stopTest();
        
        List<ContentDocumentLink> conDocLinkList = [SELECT Id,ContentDocumentId FROM ContentDocumentLink WHere LinkedEntityId =: carta.Id];
        
        System.AssertEquals(0, conDocLinkList.size());
    }
    
}