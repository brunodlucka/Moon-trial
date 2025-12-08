@isTest
public class EnvioBiometriaFacialUseCaseTest {
    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, false);
        oportunidade.CPF__c = '12345678900';
        insert oportunidade;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'PostAuthClearSaleBiometriaAPI';
        request.Endpoint__c = '/authentication/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';        
        request.TimeOut__c = 20000; 
        request.Named_Credential__c = 'ClearSaleBiometria';
        requests.add(request);

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'PostBioLinkClearSaleBiometriaAPI';
        request2.Endpoint__c = '/transaction/{id}/biometrics';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';        
        request2.TimeOut__c = 20000; 
        request2.Named_Credential__c = 'ClearSaleBiometria';
        requests.add(request2);

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.Name = 'PostTransactionClearSaleBiometriaAPI';
        request3.Endpoint__c = '/transaction/';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'POST';        
        request3.TimeOut__c = 20000; 
        request3.Named_Credential__c = 'ClearSaleBiometria';
        requests.add(request3);

        insert requests;
    }

    @isTest 
    static void executeTest(){

        Opportunity oportunidade = [SELECT Id, AccountId, CPF__c, DataDeNascimentoDoCliente__c, Name, ContactId, ContadorEnvioBiometriaFacialRetry__c FROM Opportunity LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());      

        Test.startTest();
            System.enqueueJob(new EnvioBiometriaFacialUseCase(oportunidade));
        Test.stopTest();

    }

    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(201);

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