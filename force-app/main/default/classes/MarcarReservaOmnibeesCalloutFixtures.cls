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

    public static StaticResourceCalloutMock criarMockDeSucesso () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('MarcarReservaOmnibeesSucesso');

        return mock;
    }
}