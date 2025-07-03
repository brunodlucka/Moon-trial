@isTest
public class RDStationEnviarDadosDeReservaUseCaseTest {
    
    @TestSetup
    static void makeData() {

        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Resgate_Trigger__c = true;   
        insert tf;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito, CasePickListsValues.ASSUNTO_MARCACAO_DE_RESERVA, null);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;

        Request_Parameters__c requestAuth = new Request_Parameters__c();
        requestAuth.Name = 'ObterTokenRDStation';
        requestAuth.Endpoint__c = '	https://api.rd.services/auth/token';
        requestAuth.Content_Type__c = 'Application/json';
        requestAuth.Method__c = 'POST';        
        requestAuth.TimeOut__c = 20000;
        insert requestAuth;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'EnviarDadosDeReservaRDStation';
        request.Endpoint__c = 'https://api.rd.services/platform/contacts/email:';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';        
        request.TimeOut__c = 20000;
        insert request;        
    }

    @isTest 
    static void executarTest() {

        Account conta = [SELECT Id FROM Account LIMIT 1];

        Case caso = [SELECT Id FROM Case LIMIT 1];
        
        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;
        resgate.Check_in__c = System.today().addDays(30);
        resgate.Check_out__c = System.today().addDays(35);

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Test.startTest();
        insert resgate;            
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