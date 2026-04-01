@isTest
public class BatchMarcarResgateParaReprocessarTest {

    @TestSetup
    static void makeData() {

        Account conta = TestUtils.criarConta(true);

        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = IdExternoDeAdministracaodeAssuntos.MARCACAO_DE_RESERVA;
        insert assunto;

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.IdVindiComplemento__c = '872082';
        resgate.ComplementoCanceladoVindi__c = false;
        insert resgate;

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItemAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }

    @isTest
    public static void testePorQueryPadrao() {

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock getProduct = new StaticResourceCalloutMock();
        getProduct.setStaticResource('GetProductItemResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/872082', getProduct);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
            BatchMarcarResgatesParaReprocessamento batchInstance = new BatchMarcarResgatesParaReprocessamento();
            Database.executeBatch(batchInstance);
        Test.stopTest();

        Resgate__c resgate = [SELECT Reprocessamento__c FROM Resgate__c LIMIT 1];

        System.assertEquals(false, resgate.Reprocessamento__c);
    }
}