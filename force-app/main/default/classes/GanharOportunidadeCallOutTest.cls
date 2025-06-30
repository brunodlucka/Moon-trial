@isTest
public class GanharOportunidadeCallOutTest {

    @TestSetup
    static void makeData() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'GanharOportunidade';
        request.Endpoint__c = '/services/apexrest/v1/ganhar-oportunidade/';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ObterTokenOrgSF';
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
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, true);
    }

    @isTest
    public static void deveGanharOportunidadePelaCallOutTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockToken = new StaticResourceCalloutMock();
        mockToken.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', mockToken);
        
        StaticResourceCalloutMock mockGanharOp = new StaticResourceCalloutMock();
        mockGanharOp.setStaticResource('GanharOportunidadeResource');
        mockGanharOp.setStatusCode(200);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/ganhar-oportunidade/' + opp.Id + '-2024-04-10', mockGanharOp);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        String periodo = '{"duration":2591999,"end_at":"2024-05-09T23:59:59.000-03:00","start_at":"2024-04-10T00:00:00.000-03:00","cycle":1,"billing_at":"2024-04-10T00:00:00.000-03:00","id":12868556}';

        Test.startTest();
        GanharOportunidadeCallOut callout = new GanharOportunidadeCallOut(new Log());
        Boolean sucesso = callout.ganharOportunidade(opp.Id, periodo);
        Test.stopTest();

        Assert.isTrue(sucesso);
    }
}