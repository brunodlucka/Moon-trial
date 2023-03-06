@isTest
public class TokenOrgTest {

    private static final String OBTER_TOKEN_ORG = 'ObterTokenOrg';

    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = OBTER_TOKEN_ORG;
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
    public static void obterTokenTest() {
        StaticResourceCalloutMock tokenMock = new StaticResourceCalloutMock();
        tokenMock.setStaticResource('TokenResource');
        Test.setMock(HttpCalloutMock.class, tokenMock);

        Test.startTest();
        String token = new TokenOrg(OBTER_TOKEN_ORG, new Log()).obter();
        Test.stopTest();

        Assert.isNotNull(token);
    }
}