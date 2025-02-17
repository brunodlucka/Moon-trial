@isTest
public class UpgradeAsyncEventHandlerTest {

    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void deveExecutarEventoDePlataformaUpgradeAsyncTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();    

        Test.startTest();
        UpgradeAsync__e event = new UpgradeAsync__e();
        event.AssinaturaAtual__c = assinatura.Id;
        event.AssinaturaNova__c = assinatura.Id;
        event.Caso__c = caso.Id;    
        Database.SaveResult saveResult = EventBus.publish(event);
        Test.stopTest();

        Assert.isTrue(saveResult.isSuccess());
    }
}