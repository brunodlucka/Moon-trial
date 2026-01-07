@isTest
public class LimiteDeCreditoPosValorUseCaseTest {

    @TestSetup
    static void makeData(){

        FaturaVindiCalloutBuilderTest.setupMockInitializer();

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, false);
        oportunidade.Amount = 500;
        oportunidade.Limite_de_Credito__c = 501;
        oportunidade.Forma_de_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
        oportunidade.IdVindiPerfilPagamento__c = '123';
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.REATIVACAO;
        oportunidade.Recorrencia__c = OpportunityPickListsValues.ANUAL_CARTAO_CREDITO;
        insert oportunidade;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        Request_Parameters__c request2 = new Request_Parameters__c ();
        request2.Name = 'CriaPerfilPagamentoVindi';
        request2.Endpoint__c = '/payment_profiles';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        requests.add(request2);

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.Name = 'PostAuthClearSaleBiometriaAPI';
        request3.Endpoint__c = '/authentication/';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'POST';        
        request3.TimeOut__c = 20000; 
        request3.Named_Credential__c = 'ClearSaleBiometria';
        requests.add(request3);

        Request_Parameters__c request4 = new Request_Parameters__c();
        request4.Name = 'PostBioLinkClearSaleBiometriaAPI';
        request4.Endpoint__c = '/transaction/{id}/biometrics';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'POST';        
        request4.TimeOut__c = 20000; 
        request4.Named_Credential__c = 'ClearSaleBiometria';
        requests.add(request4);

        Request_Parameters__c request5 = new Request_Parameters__c();
        request5.Name = 'PostTransactionClearSaleBiometriaAPI';
        request5.Endpoint__c = '/transaction/';
        request5.Content_Type__c = 'Application/json';
        request5.Method__c = 'POST';        
        request5.TimeOut__c = 20000; 
        request5.Named_Credential__c = 'ClearSaleBiometria';
        requests.add(request5);

        insert requests;
    }

    @isTest 
    static void executarTeste(){

        List<Opportunity> oportunidadeLista = [SELECT Id, ContadorEnvioBiometriaFacialRetry__c,IgnorarAdimplenciaDoCartao__c, Biolink__c, Origem_da_Oportunidade__c, Amount, AccountId, StageName, Limite_de_Credito__c, Forma_de_Pagamento__c, IdVindiPerfilPagamento__c, Tipo_da_Oportunidade__c, Descricao_de_Pendencia__c, Parecer_do_Analista__c, Carencia__c, Recorrencia__c FROM Opportunity];
        Map<Id,Opportunity> oportunidadeMap = new Map<Id,Opportunity>();
        Opportunity oportunidadeTeste = new Opportunity();
        oportunidadeTeste.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidadeMap.put(oportunidadeLista[0].Id, oportunidadeTeste);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());      

        Test.startTest();
            new LimiteDeCreditoPosValorUseCase(oportunidadeMap,oportunidadeLista).executar();
        Test.stopTest();

    }

    @isTest 
    static void executarAmountMaiorQueLimiteTeste(){

        List<Opportunity> oportunidadeLista = [SELECT Id, Amount, IgnorarAdimplenciaDoCartao__c, AccountId, Origem_da_Oportunidade__c, Biolink__c, StageName, Limite_de_Credito__c, Forma_de_Pagamento__c, IdVindiPerfilPagamento__c, Tipo_da_Oportunidade__c, Descricao_de_Pendencia__c, Parecer_do_Analista__c, Carencia__c, Recorrencia__c FROM Opportunity];
        Map<Id,Opportunity> oportunidadeMap = new Map<Id,Opportunity>();
        Opportunity oportunidadeTeste = new Opportunity();
        oportunidadeTeste.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidadeLista[0].Amount = 1200;
        oportunidadeMap.put(oportunidadeLista[0].Id, oportunidadeTeste);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());      

        Test.startTest();
            new LimiteDeCreditoPosValorUseCase(oportunidadeMap,oportunidadeLista).executar();
        Test.stopTest();
        List<Opportunity> oportunidadeListaResultado = [SELECT Id, Parecer_do_Analista__c FROM Opportunity];
        System.assertEquals(OpportunityPickListsValues.COM_PENDENCIAS, oportunidadeListaResultado[0].Parecer_do_Analista__c);
    }

    @isTest 
    static void execultarBemMenorQueLimite(){

        List<Opportunity> oportunidadeLista = [SELECT Id, Amount, ContadorEnvioBiometriaFacialRetry__c,IgnorarAdimplenciaDoCartao__c, AccountId, Origem_da_Oportunidade__c, Biolink__c, StageName, Limite_de_Credito__c, Forma_de_Pagamento__c, IdVindiPerfilPagamento__c, Tipo_da_Oportunidade__c, Descricao_de_Pendencia__c, Parecer_do_Analista__c, Carencia__c, Recorrencia__c FROM Opportunity];
        Map<Id,Opportunity> oportunidadeMap = new Map<Id,Opportunity>();
        Opportunity oportunidadeTeste = new Opportunity();
        oportunidadeTeste.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidadeLista[0].Amount = 250;
        oportunidadeMap.put(oportunidadeLista[0].Id, oportunidadeTeste);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());      

        Test.startTest();
            new LimiteDeCreditoPosValorUseCase(oportunidadeMap,oportunidadeLista).executar();
        Test.stopTest();
        List<Opportunity> oportunidadeListaResultado = [SELECT Id, Carencia__c FROM Opportunity];
        System.assertEquals(OpportunityPickListsValues.UMA_PARCELA, oportunidadeListaResultado[0].Carencia__c);
    }

    @isTest 
    static void execultarPoucoMenorQueLimite(){

        List<Opportunity> oportunidadeLista = [SELECT Id, Amount, ContadorEnvioBiometriaFacialRetry__c,IgnorarAdimplenciaDoCartao__c, AccountId, Origem_da_Oportunidade__c, Biolink__c, StageName, Limite_de_Credito__c, Forma_de_Pagamento__c, IdVindiPerfilPagamento__c, Tipo_da_Oportunidade__c, Descricao_de_Pendencia__c, Parecer_do_Analista__c, Carencia__c, Recorrencia__c FROM Opportunity];
        Map<Id,Opportunity> oportunidadeMap = new Map<Id,Opportunity>();
        Opportunity oportunidadeTeste = new Opportunity();
        oportunidadeTeste.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidadeLista[0].Amount = 380;
        oportunidadeMap.put(oportunidadeLista[0].Id, oportunidadeTeste);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());      

        Test.startTest();
            new LimiteDeCreditoPosValorUseCase(oportunidadeMap,oportunidadeLista).executar();
        Test.stopTest();
        List<Opportunity> oportunidadeListaResultado = [SELECT Id, Carencia__c FROM Opportunity];
        System.assertEquals(OpportunityPickListsValues.UMA_PARCELA, oportunidadeListaResultado[0].Carencia__c);
    }

    @isTest 
    static void execultarPoucoMaiorQueLimite(){

        List<Opportunity> oportunidadeLista = [SELECT Id, Amount, ContadorEnvioBiometriaFacialRetry__c,IgnorarAdimplenciaDoCartao__c, AccountId, Origem_da_Oportunidade__c, Biolink__c, StageName, Limite_de_Credito__c, Forma_de_Pagamento__c, IdVindiPerfilPagamento__c, Tipo_da_Oportunidade__c, Descricao_de_Pendencia__c, Parecer_do_Analista__c, Carencia__c, Recorrencia__c FROM Opportunity];
        Map<Id,Opportunity> oportunidadeMap = new Map<Id,Opportunity>();
        Opportunity oportunidadeTeste = new Opportunity();
        oportunidadeTeste.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidadeLista[0].Amount = 755;
        oportunidadeLista[0].Forma_de_Pagamento__c = OpportunityPickListsValues.MENSAL;
        oportunidadeLista[0].IgnorarAdimplenciaDoCartao__c = true;
        oportunidadeMap.put(oportunidadeLista[0].Id, oportunidadeTeste);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());      

        Test.startTest();
            new LimiteDeCreditoPosValorUseCase(oportunidadeMap,oportunidadeLista).executar();
        Test.stopTest();
        List<Opportunity> oportunidadeListaResultado = [SELECT Id, Carencia__c FROM Opportunity];
        System.assertEquals(OpportunityPickListsValues.TRES_PARCELAS, oportunidadeListaResultado[0].Carencia__c);
    }

    @isTest 
    static void executarBBRealizaTeste(){

        List<Opportunity> oportunidadeLista = [SELECT Id, Amount, IgnorarAdimplenciaDoCartao__c, AccountId, Biolink__c, Origem_da_Oportunidade__c, StageName, Limite_de_Credito__c, Forma_de_Pagamento__c, IdVindiPerfilPagamento__c, Tipo_da_Oportunidade__c, Descricao_de_Pendencia__c, Parecer_do_Analista__c, Carencia__c, Recorrencia__c FROM Opportunity];
        Map<Id,Opportunity> oportunidadeMap = new Map<Id,Opportunity>();
        Opportunity oportunidadeTeste = new Opportunity();
        oportunidadeTeste.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidadeLista[0].Forma_de_Pagamento__c = OpportunityPickListsValues.BB_REALIZA;
        oportunidadeMap.put(oportunidadeLista[0].Id, oportunidadeTeste);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());      

        Test.startTest();
            new LimiteDeCreditoPosValorUseCase(oportunidadeMap,oportunidadeLista).executar();
        Test.stopTest();

        List<Opportunity> oportunidadeListaResultado = [SELECT Id, Descricao_de_Pendencia__c FROM Opportunity];

        System.assertEquals('Método de Pagamento BB Realiza. Oportunidade direcionada para Análise de Crédito Manual.', oportunidadeListaResultado[0].Descricao_de_Pendencia__c);

    }

    @isTest 
    static void executarPIXTeste(){

        List<Opportunity> oportunidadeLista = [SELECT Id, Amount, ContadorEnvioBiometriaFacialRetry__c,IgnorarAdimplenciaDoCartao__c, StageName, Biolink__c, Origem_da_Oportunidade__c, AccountId, Limite_de_Credito__c, Forma_de_Pagamento__c, IdVindiPerfilPagamento__c, Tipo_da_Oportunidade__c, Descricao_de_Pendencia__c, Parecer_do_Analista__c, Carencia__c, Recorrencia__c FROM Opportunity];
        Map<Id,Opportunity> oportunidadeMap = new Map<Id,Opportunity>();
        Opportunity oportunidadeTeste = new Opportunity();
        oportunidadeTeste.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidadeLista[0].Forma_de_Pagamento__c = OpportunityPickListsValues.PIX;
        oportunidadeMap.put(oportunidadeLista[0].Id, oportunidadeTeste);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());      

        Test.startTest();
            new LimiteDeCreditoPosValorUseCase(oportunidadeMap,oportunidadeLista).executar();
        Test.stopTest();

        List<Opportunity> oportunidadeListaResultado = [SELECT Id, Carencia__c FROM Opportunity];

        System.assertEquals('1 parcela', oportunidadeListaResultado[0].Carencia__c);

    }

    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            PerfilPagamentoVindiCallOut.PaymentProfileResponse PaymentProfileResponse = new PerfilPagamentoVindiCallOut.PaymentProfileResponse();
            PaymentProfileResponse.statusCode = 200;

            PerfilPagamentoVindiCallOut.PaymentProfile payment_profile = new PerfilPagamentoVindiCallOut.PaymentProfile();
            payment_profile.card_number_first_six = '123456';
            payment_profile.card_number_last_four = '7890';
            payment_profile.id = '123';

            PaymentProfileResponse.payment_profile = payment_profile;

            PerfilPagamentoVindiCallOut.PaymentProfileVerify transaction_z = new PerfilPagamentoVindiCallOut.PaymentProfileVerify();
            transaction_z.payment_profile_id = '123';
            transaction_z.status = 'Active';

            PaymentProfileResponse.transaction_z = transaction_z;

            if(req.getEndpoint().contains('card_number_first_six')){
                PerfilPagamentoVindiCallOut.PaymentProfileList PaymentProfileList = new PerfilPagamentoVindiCallOut.PaymentProfileList();
                PerfilPagamentoVindiCallOut.PaymentProfilesResponse PaymentProfilesResponse = new PerfilPagamentoVindiCallOut.PaymentProfilesResponse();
                PaymentProfilesResponse.id = '123';

                List<PerfilPagamentoVindiCallOut.PaymentProfilesResponse> PaymentProfilesResponseList = new List<PerfilPagamentoVindiCallOut.PaymentProfilesResponse>();
                PaymentProfilesResponseList.add(PaymentProfilesResponse);

                PerfilPagamentoVindiCallOut.Customer Customer = new PerfilPagamentoVindiCallOut.Customer();
                Customer.id = '456';
                PaymentProfilesResponse.customer = Customer;
                PaymentProfileList.payment_profiles = PaymentProfilesResponseList;
                res.setBody(JSON.serialize(PaymentProfileList));
            }else {

                if(req.getEndpoint().contains('Vindi/bills')){
                    FaturaVindiCallout.BillResponse callOutReponse = FaturaVindiCalloutBuilderTest.declare().buildBillResponse();
                    res.setBody(Json.serialize(callOutReponse));
                }else {
                    res.setBody(JSON.serialize(PaymentProfileResponse));
                }
                
            }
            if(req.getEndpoint().contains('authentication')){
                res.setStatusCode(200);
                ClearSaleBiometriaCacheTokenManager.Resposta resposta = new ClearSaleBiometriaCacheTokenManager.Resposta();
                resposta.token = '123456';
                resposta.expiresInSeconds = 20000;
                res.setBody(Json.serialize(resposta));
            }
            if(req.getEndpoint().contains('/biometrics')){
                res.setBody('{"url": "teste.com"}');
            }else {
                if(req.getEndpoint().contains('/transaction/')){
                    res.setBody('{"id": "asdas123asd"}');
                }
            }

            return res;
        }
    }
}