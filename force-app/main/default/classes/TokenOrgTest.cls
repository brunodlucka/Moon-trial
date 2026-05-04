@isTest
public class TokenOrgTest {

    private static final String OBTER_TOKEN_ORG = 'ObterTokenOrg';
<<<<<<< HEAD
    private static final String INTROSPECTAR_TOKEN_ORG = 'IntrospectarTokenOrg';

    @TestSetup
    public static void criarDados() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

=======

    @TestSetup
    public static void criarDados() {
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = OBTER_TOKEN_ORG;
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/token';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        request.Username__c = 'username';
        request.Password__c = 'password';
<<<<<<< HEAD
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = INTROSPECTAR_TOKEN_ORG;
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/introspect';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        requests.add(request);

        insert requests;
=======

        insert request;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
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
<<<<<<< HEAD

    @isTest
    public static void introspectTokenTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock tokenMock = new StaticResourceCalloutMock();
        tokenMock.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', tokenMock);

        StaticResourceCalloutMock introspectTokenMock = new StaticResourceCalloutMock();
        introspectTokenMock.setStaticResource('IntrospectTokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/introspect', introspectTokenMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        Log log = new Log();
        TokenOrg tokenOrg = new TokenOrg(log);

        tokenOrg.setParams('ObterTokenOrg');
        String token = tokenOrg.obter();

        tokenOrg.setParams('IntrospectarTokenOrg');
        TokenOrg.ResponseToken introspectToken = tokenOrg.introspect(token);
        Test.stopTest();

        Assert.isNotNull(introspectToken);
        Assert.isNotNull(introspectToken.token);
        Assert.isNotNull(introspectToken.obterDataHoraValidadeToken());
    }
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
}