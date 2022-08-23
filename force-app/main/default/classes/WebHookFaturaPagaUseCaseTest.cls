@isTest
public class WebHookFaturaPagaUseCaseTest {

    @testSetup
    public static void criarDadosTest() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'GanharOportunidade';
        request.Endpoint__c = 'https://montrealviagens--dev1.my.salesforce.com/services/data/v51.0/sobjects/Opportunity/';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ObterTokenOrg';
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/token';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        request.Username__c = 'username';
        request.Password__c = 'password';
        requests.add(request);

        insert requests;

        Account conta = TestUtils.criarConta(true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA, true);
    }

    @isTest
    public static void recebimentoWebHookFaturaPagaTaxaDeVerificacaoDeveGanharOportunidadeTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Epoch_Vindi_Fatura__c = '1.637.083.956.628';
        opp.IdVindiFatura__c = '3821392';
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        update opp;

        String payload = '{"event":{"type": "bill_paid","created_at": "2020-08-21T15:54:38.963-03:00","data": {"bill": {"id": 3821392,"code": "1.637.083.956.628","status": "paid","subscription": {"id": null,"code": "1.637.083.956.628","bill_items": [{"amount": "-5.0","quantity": null,"pricing_range_id": null,"description": null,"pricing_schema": null,"product": {"id": 57690,"name": "curso 1","code": null},"discount": {"amount": null}}]}}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);

        StaticResourceCalloutMock ganharOportunidade = new StaticResourceCalloutMock();
        ganharOportunidade.setStaticResource('GanharOportunidadeResource');
        ganharOportunidade.setStatusCode(200);
        multiStaticMock.addRequestMock('https://montrealviagens--dev1.my.salesforce.com/services/data/v51.0/sobjects/Opportunity/'+ opp.Id, ganharOportunidade);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        WebHookController.handleNotification();
        Test.stopTest();

        Log__c log = [SELECT Id, Cotacao__c  FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_FATURA_PAGA];
        System.assert(log != null, 'Deveria ter gerado um log do tipo WebHook Fatura Emitida');
        System.assert(log.Cotacao__c != null, 'Deveria ter vinculado o log a cotação');

        //Impossível testar. Alteração da fase é feita por integração
        //opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        //System.assertEquals(OpportunityPickListsValues.FECHADOGANHO, opp.StageName);
    }
    
    @isTest
    public static void recebimentoWebHookFaturaPagaDeveFinalizarCasoTest() {
        User u = new User(
                FirstName = 'TestFN2',
                LastName = 'TestLN2',
                Email = 'testsf2@invalid.com',
                ProfileId = [SELECT id, Name FROM Profile WHERE Name LIKE '%Administrador%' LIMIT 1].Id,
                Username = 'testsf2vjkf2@invalidtest.com',
                Title = 'TestTitle',
                Alias = 'TeA2',
                TimeZoneSidKey = 'America/Sao_Paulo',
                LanguageLocaleKey = 'pt_BR',
                LocaleSidKey = 'pt_BR',
                EmailEncodingKey = 'UTF-8',
                //ContactId = c.Id,
                isActive = true
            );
            insert u;
        
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opp.Epoch_Vindi_Fatura__c = '1.637.083.956.628';
        opp.IdVindiFatura__c = '3821392';
        opp.StageName = OpportunityPickListsValues.VALIDACAO_DADOS_BANCARIOS;
        opp.Bypass_Validacao__c = true;
        update opp;

		Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.criarContato(conta,true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
		
		Case caso = TestUtils.criarCaso(false, conta, contato, assunto);
        caso.status = 'Novo';
        caso.Id_Fatura_Vindi__c = '3821392';
        caso.RecordTypeId = [SELECT ID, DeveloperName FROM RecordType WHERE SobjectType = 'Case' AND DeveloperName = 'Cobranca' LIMIT 1].id;
        caso.OwnerId = u.id;
        insert caso;

        String payload = '{"event":{"type": "bill_paid","created_at": "2020-08-21T15:54:38.963-03:00","data": {"bill": {"id": 3821392,"code": "1.637.083.956.628","status": "paid","subscription": {"id": 38213922,"code": "1.637.083.956.628","bill_items": [{"amount": "-5.0","quantity": null,"pricing_range_id": null,"description": null,"pricing_schema": null,"product": {"id": 57690,"name": "curso 1","code": null},"discount": {"amount": null}}]}}}}}';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/montreal/pushwebhook';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody  = Blob.valueOf(payload);
        RestContext.request = request;
        RestContext.response = response;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);

        StaticResourceCalloutMock ganharOportunidade = new StaticResourceCalloutMock();
        ganharOportunidade.setStaticResource('GanharOportunidadeResource');
        ganharOportunidade.setStatusCode(200);
        multiStaticMock.addRequestMock('https://montrealviagens--dev1.my.salesforce.com/services/data/v51.0/sobjects/Opportunity/'+ opp.Id, ganharOportunidade);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        WebHookController.handleNotification();
        Test.stopTest();
		List<Case> casos = [SELECT ID,Status FROM Case WHERE Status = 'Finalizado'];
        Log__c log = [SELECT Id, Cotacao__c  FROM Log__c WHERE Tipo__c =: LogTipo.WEBHOOK_FATURA_PAGA];
        System.assert(log != null, 'Deveria ter gerado um log do tipo WebHook Fatura Emitida');
     
        System.assert(casos.size()>0);
    }

    @isTest
    public static void cobrirCamposGravadosNoLogTest() {

        String payload = '{"bill": {"id":"444" ,"code": "5351","status": "paid", "installments":"install", "subscription":{"id":"5165", "code":"31"}}}';

        WebHookFaturaPagaUseCase.Data data = (WebHookFaturaPagaUseCase.Data)Json.deserialize(payload, WebHookFaturaPagaUseCase.Data.class);

        System.assert(data.bill != null);
        System.assert(data.bill.id != null);
        System.assert(data.bill.code != null);
        System.assert(data.bill.status != null);
        System.assert(data.bill.installments != null);
        System.assert(data.bill.subscription.code != null);
        System.assert(data.bill.subscription.id != null);
    }
}