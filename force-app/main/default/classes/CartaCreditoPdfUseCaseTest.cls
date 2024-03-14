@isTest
public class CartaCreditoPdfUseCaseTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = testUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Carta_de_Credito_Trigger__c = true;
        insert checkBoxTrigger;
    }
    @isTest 
    static void executarTest(){
        Case caso = [Select Id, AccountId From Case Limit 1];
        Carta_de_Credito__c cartaCredito = TestUtils.criarCartaDeCredito(caso, 50000);
        
        insert cartaCredito;
        
        Map<id, Carta_de_Credito__c> cartaCreditoMap = new Map <id, Carta_de_Credito__c>();
        cartaCreditoMap.put(cartaCredito.id, cartaCredito);

        Test.startTest();
        CartaCreditoPdfUseCase cartaCreditoPdfUseCase = new CartaCreditoPdfUseCase(cartaCreditoMap);
        cartaCreditoPdfUseCase.executar();
        Test.stopTest();

        ContentDocumentLink contentDocumentLinkTest = [Select Id From ContentDocumentLink Where LinkedEntityId = :cartaCredito.Id Limit 1];

        System.assert(contentDocumentLinkTest != null);
    }
}