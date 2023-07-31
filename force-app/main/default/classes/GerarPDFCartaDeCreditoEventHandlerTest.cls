@isTest
public class GerarPDFCartaDeCreditoEventHandlerTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Carta_de_Credito__c cartaDeCredito = TestUtils.criarCartaDeCredito(caso, 1000);
        insert cartaDeCredito;
    }

    @isTest
    public static void deveDispararOPlatformEventDaGeracaoDoPDFCartaDeCreditoTest() {
        Carta_de_Credito__c cartaDeCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();

        Gerar_PDF_Event__e event = new Gerar_PDF_Event__e();
        event.Carta_de_credito_ID__c = cartaDeCredito.Id;

        Test.startTest();
        Database.SaveResult saveResult = EventBus.publish(event);
        Test.stopTest();

        Assert.isTrue(saveResult.isSuccess());
    }
}