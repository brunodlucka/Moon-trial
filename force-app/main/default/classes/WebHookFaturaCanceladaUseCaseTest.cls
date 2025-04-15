@isTest
public class WebHookFaturaCanceladaUseCaseTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Name = 'Cobrança Manual';
        insert assunto;

        Case caso = TestUtils.criarCaso(false, conta, contato, assunto);
        caso.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
        caso.Id_Fatura_Vindi__c = '1';
        insert caso;
    }

    @isTest
    public static void deveDispararWebHookDeFaturaCanceladaComSucessoTest() {
        // String payload = '{"event":{"type": "bill_canceled","created_at": "2020-08-21T15:54:38.963-03:00","data": {"bill": {"id": "1","code": "1.637.083.956.628","status": "paid","subscription": {"id": 38213922,"code": "1.637.083.956.628","bill_items": [{"amount": "-5.0","quantity": null,"pricing_range_id": null,"description": null,"pricing_schema": null,"product": {"id": 57690,"name": "curso 1","code": null},"discount": {"amount": null}}]}}}}}';
        String payload = '{"event":{"type":"bill_canceled","created_at":"2020-08-21T15:54:38.963-03:00","data":{"bill":{"id":"1","code":"1.637.083.956.628","status":"paid","customer":{"id":"1260087"},"subscription":{"id":38213922,"code":"1.637.083.956.628","bill_items":[{"amount":"-5.0","quantity":null,"pricing_range_id":null,"description":null,"pricing_schema":null,"product":{"id":57690,"name":"curso 1","code":null},"discount":{"amount":null}}]}}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        WebHookController.handleNotification();
        Test.stopTest();

        List<Case> casos = [SELECT ID,Status FROM Case WHERE Status = 'Finalizado'];
        // Assert.isFalse(casos.isEmpty());
    }
}