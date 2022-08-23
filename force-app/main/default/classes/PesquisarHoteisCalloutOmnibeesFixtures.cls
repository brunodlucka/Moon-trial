@IsTest
public class PesquisarHoteisCalloutOmnibeesFixtures {
    public static Request_Parameters__c criarConfiguracaoPesquisarHoteisOmnibees () {
        Request_Parameters__c configuracao = new Request_Parameters__c();
        
        configuracao.Name = 'PesquisarHoteisOmnibees ';
        configuracao.Method__c = 'POST';
        configuracao.Endpoint__c = '/api/Pull/HotelSearch';
        configuracao.Content_Type__c = 'application/json';
        configuracao.Named_Credential__c = 'Omnibees';
        configuracao.TimeOut__c = 120000;

        return configuracao;
    }

    public static StaticResourceCalloutMock criarMockDeSucesso () {        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('PesquisarHoteisOmnibeesSucesso');

        return mock;
    }

    public static StaticResourceCalloutMock criarMockDeNaoEncontrado () {        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('PesquisarHoteisOmnibeesNaoEncontrado');

        return mock;
    }
}