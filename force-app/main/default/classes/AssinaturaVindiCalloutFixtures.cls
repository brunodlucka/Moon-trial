@IsTest
public class AssinaturaVindiCalloutFixtures {
    public static Request_Parameters__c criarParametroGerarPeriodoNaAssinaturaVindi () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.name = 'GerarPeriodoNaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/{id}/renew';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        return request;
    }

    public static HttpCalloutMock criarMockCriarPeriodoNaAssinaturaVindi () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(201);
        mock.setStaticResource('CriarPeriodoNaAssinaturaVindiResource');

        return mock;
    }
}