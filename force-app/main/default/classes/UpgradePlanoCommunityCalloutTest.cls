@isTest
public class UpgradePlanoCommunityCalloutTest {

    @isTest
    public static void deveChamarUpgradePlanoCalloutComSucesso() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'UpgradePlano';
        request.Endpoint__c = '/services/apexrest/v1/upgrade-plano-community';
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
        
        StaticResourceCalloutMock upgradePlanoMock = new StaticResourceCalloutMock();
        upgradePlanoMock.setStaticResource('UpgradePlanoResource');
        upgradePlanoMock.setStatusCode(200);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/upgrade-plano-community', upgradePlanoMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        UpgradePlanoAbstract.UpgradePlanoParametros parametros = new UpgradePlanoAbstract.UpgradePlanoParametros();
        parametros.assinaturaId = '';
        parametros.cicloAtual = 0;
        parametros.contaId = '';
        parametros.credito = 0;
        parametros.mensalidadePlanoUpgrade = 0;
        parametros.novoPlanoId = '';
        parametros.totalCiclos = 0;

        Test.startTest();
        String response = new UpgradePlanoCommunityCallout(new Log()).upgrade(parametros);
        Test.stopTest();

        Assert.isTrue(String.isNotEmpty(response), 'O response deve estar preenchido');
        Assert.areEqual('FECHADO_GANHO', response, 'O response deve voltar o valor FECHADO_GANHO');
    }
}