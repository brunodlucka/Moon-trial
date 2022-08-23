@isTest
public class OpportunityCallOutTest {

    @isTest
    public static void atualizarOportunidadeViaIntegracaoTest() {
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
        opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        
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
        new OpportunityCallOut(new Log()).atualizar(opp, opp.Id);
        Test.stopTest();
    }
}