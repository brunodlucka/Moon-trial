@isTest
public class MarcarReservaOmnibeesCalloutFixtures {
    public static Request_Parameters__c criarConfiguracaoCriarReservaDeHotelOmnibees () {
        Request_Parameters__c configuracao = new Request_Parameters__c();

        configuracao.Name = 'CriarReservaDeHotelOmnibees';
        configuracao.Method__c = 'POST';
        configuracao.Endpoint__c = '/api/Pull/SendHotelRes';
        configuracao.Content_Type__c = 'application/json';
        configuracao.Named_Credential__c = 'Omnibees';
        configuracao.TimeOut__c = 120000;

        return configuracao;
    }

    public static Request_Parameters__c criarConfiguracaoDeObterReservaOmnibees() {
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ObterReservasDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetBookings';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        return request;
    }

    public static StaticResourceCalloutMock criarMockDeSucesso () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('MarcarReservaOmnibeesSucesso');

        return mock;
    }
}