@isTest
public class RDStationEnviarEventosUseCaseTest {
    
    @TestSetup
    static void makeData() {

        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Oportunidade_Trigger__c = true;   
        insert tf;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity oportunidade = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, false);
        oportunidade.StageName = OpportunityPickListsValues.AGUARDANDO_ACEITE;
        oportunidade.Origem_da_Oportunidade__c = OpportunityPickListsValues.SITE;
        insert oportunidade;

        Request_Parameters__c requestAuth = new Request_Parameters__c();
        requestAuth.Name = 'ObterTokenRDStation';
        requestAuth.Endpoint__c = '	https://api.rd.services/auth/token';
        requestAuth.Content_Type__c = 'Application/json';
        requestAuth.Method__c = 'POST';        
        requestAuth.TimeOut__c = 20000;
        insert requestAuth;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'EnviarEventosRDStation';
        request.Endpoint__c = 'https://api.rd.services/platform/contacts/email:';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';        
        request.TimeOut__c = 20000;
        insert request;        
    }

    @isTest 
    static void executarTest() {

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Opportunity oportunidade = [SELECT Id, StageName, Origem_da_Oportunidade__c FROM Opportunity LIMIT 1];
        oportunidade.StageName = OpportunityPickListsValues.OPORTUNIDADE_NOVA;
        oportunidade.Origem_da_Oportunidade__c = OpportunityPickListsValues.ABANDONO_DE_CARRINHO;
        
        Test.startTest();
        update oportunidade;           
        Test.stopTest();
    }

    private class MockHttpResponseGenerator implements HttpCalloutMock {

        public HTTPResponse respond(HTTPRequest req) {

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            if(req.getEndpoint().contains('auth')) {
                RDStationCacheTokenManager.Resposta resposta = new RDStationCacheTokenManager.Resposta();
                resposta.access_token = '123456';
                resposta.expires_in = 20000;

                res.setBody(Json.serialize(resposta));
            }

            return res;
        }
    }
}