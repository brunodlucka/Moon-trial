@isTest
public class ObterTokenSalesforceServiceTest {

    @TestSetup
    static void makeData() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ObterTokenOrg';
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/token';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        request.Username__c = 'username';
        request.Password__c = 'password';
        insert request;
    }
    
    @isTest
    public static void deveRetornarOAccessTokenComSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock tokenMock = new StaticResourceCalloutMock();
        tokenMock.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', tokenMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        String access_token = ObterTokenSalesforceService.getToken();
        Test.stopTest();

        System.debug('token retornado: ' + access_token);
        
        Assert.isNotNull(access_token);
    }
}