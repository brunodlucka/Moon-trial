@isTest
public class ClearSaleAPICalloutTest {
    

    @TestSetup
    static void criarDados() {
        Request_Parameters__c request1 = new Request_Parameters__c ();
        request1.Name = 'PostAuthenticationClearSaleAPI';
        request1.Endpoint__c = '/fake';
        request1.Content_Type__c = 'Application/json';
        request1.Method__c = 'POST';
        request1.TimeOut__c = 20000;
        request1.Client_ID__c = 'id';
        request1.Client_Secret__c = 'secret';
        request1.Username__c = 'username';
        request1.Password__c = 'password';
        insert request1;
        
        Request_Parameters__c request2 = new Request_Parameters__c ();
        request2.Name = 'PostConsultaClearSaleAPI';
        request2.Endpoint__c = '/fake';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Client_ID__c = 'id';
        request2.Client_Secret__c = 'secret';
        request2.Username__c = 'username';
        request2.Password__c = 'password';
        insert request2;
    }

    @istest static void consultarCpf() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostClearSale');
        Test.setMock(HttpCalloutMock.class, mock);

        Log log = new Log();
        ClearSaleAPICallout clearSaleAPICallout = new ClearSaleAPICallout(log);
        Test.startTest();
        
        ClearSaleAPICallout.CorpoDaResposta resposta = clearSaleAPICallout.consultar('02196148148', null);
        Test.stopTest();
        
        System.AssertEquals(847, resposta.behaviourIndex);
        System.AssertEquals(true, resposta.digital);
        System.AssertEquals('d', resposta.goodFor);
        System.AssertEquals(607, resposta.postalIndex);
        System.AssertEquals(695, resposta.profileIndex);
        System.AssertEquals(658, resposta.rapportIndex);
        System.AssertEquals(666, resposta.score);
        System.AssertEquals(392, resposta.statusIndex);
        System.AssertEquals(649, resposta.varietyIndex);
    }

}