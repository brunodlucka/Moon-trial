@isTest
public class AdicaoDiariasCommunityCallOutTest {

    @isTest
    public static void chamarServicoDeAdicaoDeDiariasTest() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'AdicionarDiarias';
        request.Endpoint__c = '/services/apexrest/v1/adicao-diarias-community';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ObterTokenOrgComunidade';
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/token';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        request.Username__c = 'username';
        request.Password__c = 'password';
        requests.add(request);

        insert requests;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);
        
        StaticResourceCalloutMock adicionarDiarias = new StaticResourceCalloutMock();
        adicionarDiarias.setStaticResource('AdicionarDiariasResource');
        adicionarDiarias.setStatusCode(200);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/adicao-diarias-community', adicionarDiarias);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        AdicaoDiariasCommunityParametros parametros = new AdicaoDiariasCommunityParametros();
        parametros.assinaturaId = 'AZXH872838712872AQA';
        parametros.contaId = 'AZXH872838712872AQA';
        parametros.pricebookId = 'AZXH872838712872AQA';
        parametros.produtoId = 'AZXH872838712872AQA';

        Test.startTest();
        new AdicaoDiariasCommunityCallOut(new Log()).adicionar(parametros);
        Test.stopTest();
    }
}
