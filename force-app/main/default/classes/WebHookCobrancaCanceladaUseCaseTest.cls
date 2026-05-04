@isTest
public class WebHookCobrancaCanceladaUseCaseTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;
    }

    @isTest
    public static void deveGerarCasoDeCobrancaManualPelaRejeicaoDaCobrancaVindiComSucessoTest() {
        String payload = '{"event":{"type":"charge_canceled","created_at":"2023-10-04T09:44:14.622-03:00","data":{"charge":{"id":10890225,"amount":"310.69","status":"canceled","due_at":"2023-09-30T23:59:59.000-03:00","paid_at":"2023-10-04T00:00:00.000-03:00","installments":1,"attempt_count":0,"next_attempt":null,"print_url":null,"created_at":"2023-09-27T18:15:25.000-03:00","updated_at":"2023-10-04T09:44:14.000-03:00","last_transaction":{"id":12861469,"transaction_type":"refund","status":"success","amount":"310.69","installments":null,"gateway_message":null,"gateway_response_code":null,"gateway_authorization":"","gateway_transaction_id":null,"gateway_response_fields":null,"fraud_detector_score":null,"fraud_detector_status":null,"fraud_detector_id":null,"created_at":"2023-10-04T09:44:14.000-03:00","gateway":null,"payment_profile":null},"payment_method":{"id":6183,"public_name":"Débito em conta","name":"Dinheiro","code":"cash","type":"PaymentMethod::Cash"},"bill":{"id":11243059,"code":null},"customer":{"id":1260087,"name":"Alexandre Sérgio Teixeira","email":"heitornbresola@gmail.com","code":null}}}}}';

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

        Log__c logWebHook = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_COBRANCA_CANCELADA LIMIT 1];
<<<<<<< HEAD

        Assert.isNotNull(logWebHook, 'Deve ter gerado um log da requisição do WebHook');
=======
        Case casoCobrancaGerado = [SELECT Id FROM Case WHERE Id_Fatura_Vindi__c =: '11243059' LIMIT 1];

        Assert.isNotNull(logWebHook, 'Deve ter gerado um log da requisição do WebHook');
        Assert.isNotNull(casoCobrancaGerado, 'Deve ter gerado um caso de cobrança cancelada');
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }

    @isTest
    public static void deveGerarExceptionPorNaoEncontrarIdVindiDaContaTest() {
        String payload = '{"event":{"type":"charge_canceled","created_at":"2023-10-04T09:44:14.622-03:00","data":{"charge":{"id":10890225,"amount":"310.69","status":"canceled","due_at":"2023-09-30T23:59:59.000-03:00","paid_at":"2023-10-04T00:00:00.000-03:00","installments":1,"attempt_count":0,"next_attempt":null,"print_url":null,"created_at":"2023-09-27T18:15:25.000-03:00","updated_at":"2023-10-04T09:44:14.000-03:00","last_transaction":{"id":12861469,"transaction_type":"refund","status":"success","amount":"310.69","installments":null,"gateway_message":null,"gateway_response_code":null,"gateway_authorization":"","gateway_transaction_id":null,"gateway_response_fields":null,"fraud_detector_score":null,"fraud_detector_status":null,"fraud_detector_id":null,"created_at":"2023-10-04T09:44:14.000-03:00","gateway":null,"payment_profile":null},"payment_method":{"id":6183,"public_name":"Débito em conta","name":"Dinheiro","code":"cash","type":"PaymentMethod::Cash"},"bill":{"id":11243059,"code":null},"customer":{"id":1260088,"name":"Alexandre Sérgio Teixeira","email":"heitornbresola@gmail.com","code":null}}}}}';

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

        Log__c logException = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
<<<<<<< HEAD

        Assert.isTrue(logException != null, 'Deve ter retornado 1 registro de Log de exceção');
        Assert.isTrue(logException.Excecao__c.contains('Não foi possível identificar uma conta'));
=======
        System.debug(logException.Excecao__c);

        Assert.isTrue(logException != null, 'Deve ter retornado 1 registro de Log de exceção');
        Assert.isTrue(logException.Excecao__c.contains('Não foi possível criar o caso de cobrança cancelada'));
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}