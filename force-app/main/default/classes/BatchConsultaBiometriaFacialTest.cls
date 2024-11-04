@isTest
public class BatchConsultaBiometriaFacialTest {
   @TestSetup
   static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, false);
        oportunidade.ScoreBiometrico__c = OpportunityPickListsValues.RESULTADO_PENDENTE;
        oportunidade.StatusDaBiometriaFacial__c = OpportunityPickListsValues.ENVIADA;
        oportunidade.ClearSaleTransactionId__c = 'a37bdgf6gh86';
        insert oportunidade;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'PostAuthClearSaleBiometriaAPI';
        request.Endpoint__c = '/authentication/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';        
        request.TimeOut__c = 20000; 
        request.Named_Credential__c = 'ClearSaleBiometria';
        insert request;

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'GetBioLinkClearSaleBiometriaAPI';
        request2.Endpoint__c = '/transaction/{id}/biometrics';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'GET';        
        request2.TimeOut__c = 20000; 
        request2.Named_Credential__c = 'ClearSaleBiometria';
        insert request2;

        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Oportunidade_Trigger__c = true;  
        insert tf;

   }

   @isTest 
   static void testBatch(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());    
        Test.startTest();
            BatchConsultaBiometriaFacial consultaBiometria = new BatchConsultaBiometriaFacial();
            Database.executeBatch(consultaBiometria);

            BatchConsultaBiometriaFacial consultaBiometriaScheduler = new BatchConsultaBiometriaFacial();
            String cronExpression = '0 0 0 * * ?';
            String jobId = System.schedule('consultaBiometria', cronExpression, consultaBiometriaScheduler);

        Test.stopTest();

        Opportunity oportunidade = [SELECT Id, StatusDaBiometriaFacial__c FROM Opportunity LIMIT 1];

        System.assertEquals('Concluída', oportunidade.StatusDaBiometriaFacial__c);
   }

    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            if(req.getEndpoint().contains('authentication')){
                ClearSaleBiometriaCacheTokenManager.Resposta resposta = new ClearSaleBiometriaCacheTokenManager.Resposta();
                resposta.token = '123456';
                resposta.expiresInSeconds = 20000;

                res.setBody(Json.serialize(resposta));
            }else {
                ConsultaBiometriaFacialUseCase.ResultadoBiometria resultado =  new ConsultaBiometriaFacialUseCase.ResultadoBiometria();
                resultado.score = 80.2;
                resultado.status = 'Done';

                res.setBody(Json.serialize(resultado));
            }
            return res;
        }
    }   
}