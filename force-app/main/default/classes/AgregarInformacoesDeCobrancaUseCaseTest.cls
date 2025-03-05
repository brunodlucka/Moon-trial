@isTest
public class AgregarInformacoesDeCobrancaUseCaseTest {
    
    @TestSetup
    static void makeData() {

        Account conta = TestUtils.criarConta(true);

        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0083';
        insert assunto;
        
        Case casoAbertoDeCobranca = TestUtils.criarCaso(false, conta, contato, assunto);
        casoAbertoDeCobranca.Status = CasePickListsValues.NOVO;
        casoAbertoDeCobranca.RecordTypeId = CasoTipoDeRegistro.COBRANCA;
        casoAbertoDeCobranca.QuantidadeDeFaturas__c = 1;
        casoAbertoDeCobranca.ValorTotalEmAtraso__c = 100;
        casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c = System.today().addDays(-10);
        casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c = '12345678#2025-02-17,';
        insert casoAbertoDeCobranca;

        List<Empresa__c> configs = new List<Empresa__c>();
		Empresa__c config = new Empresa__c();        
        config = new Empresa__c();
        config.Name = 'TentativaConsultaCartaoCredito';
        config.Valor__c = '1';
        configs.add(config);
        
        config = new Empresa__c();
        config.Name = 'TentativaConsultaCartaoDebito';
        config.Valor__c = '1';
        configs.add(config);

        insert configs;
    }

    @isTest
    public static void agregarInformacoesDeCobrancaTeste() {

        String payload = '{"event":{"type":"charge_rejected","created_at":"2025-02-17T16:55:25.310-03:00","data":{"charge":{"id":14931458,"amount":"100.0","status":"pending","due_at":"2025-02-17T23:59:59.000-03:00","bill":{"id":12345679},"customer":{"id":1260087,"name":"Test Account","email":"email@test.com"},"payment_method":{"type":"PaymentMethod::CreditCard","public_name":"Cartão de crédito","name":"Cartão de crédito","id":6182,"code":"credit_card"}}}}}';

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

        Case casoAbertoDeCobranca = [SELECT Id, QuantidadeDeFaturas__c, ValorTotalEmAtraso__c FROM Case LIMIT 1];
        
        Assert.areEqual(2, casoAbertoDeCobranca.QuantidadeDeFaturas__c);
        Assert.areEqual(200, casoAbertoDeCobranca.ValorTotalEmAtraso__c);
    }

    @isTest
    public static void deduzirInformacoesDeCobrancaTeste() {

        String payload = '{"event":{"type":"bill_paid","created_at":"2025-02-17T17:39:59.403-03:00","data":{"bill":{"id":12345678,"code":null,"amount":"100.0","installments":1,"status":"paid","seen_at":null,"billing_at":null,"due_at":"2025-02-17T23:59:59.000-03:00","created_at":"2025-02-17T16:55:24.000-03:00","updated_at":"2025-02-17T17:39:59.000-03:00","bill_items":[{"id":24811020,"amount":"100.0","quantity":null,"pricing_range_id":null,"description":"","pricing_schema":null,"product":{"id":159907,"name":"Básico Duplo","code":"BASICODUPLO"},"product_item":null,"discount":null}],"customer":{"id":1260087,"name":"Test Account","email":"email@test.com"},"period":{"duration":2591999,"end_at":"2025-03-16T16:55:24.000-03:00","start_at":"2025-02-17T16:55:24.000-03:00","cycle":1,"billing_at":"2025-02-17T16:55:24.000-03:00","id":12868556},"subscription":{"customer":{"code":null,"id":1260087,"name":"Test Account","email":"email@test.com"},"plan":{"code":null,"name":"Montreal Viagens","id":63984},"code":null,"id":1}}}}}';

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

        Case casoAbertoDeCobranca = [SELECT Id, QuantidadeDeFaturas__c, ValorTotalEmAtraso__c, Status FROM Case LIMIT 1];

        Assert.areEqual(0, casoAbertoDeCobranca.QuantidadeDeFaturas__c);
        Assert.areEqual(0, casoAbertoDeCobranca.ValorTotalEmAtraso__c);
        Assert.areEqual('Finalizado', casoAbertoDeCobranca.Status);
    }
}