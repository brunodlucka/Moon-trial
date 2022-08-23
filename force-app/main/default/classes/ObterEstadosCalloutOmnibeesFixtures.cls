@IsTest
public class ObterEstadosCalloutOmnibeesFixtures {
    public static Request_Parameters__c criarConfiguracaoObterEstadosOmnibees () {
        Request_Parameters__c configuracao = new Request_Parameters__c();
        
        configuracao.Name = 'ObterEstadosOmnibees';
        configuracao.Method__c = 'POST';
        configuracao.Endpoint__c = '/api/Pull/GetStateList';
        configuracao.Content_Type__c = 'application/json';
        configuracao.Named_Credential__c = 'Omnibees';
        configuracao.TimeOut__c = 120000;

        return configuracao;
    }

    public static StaticResourceCalloutMock criarMockDeSucesso () {        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('ObterEstadosOmnibeesSucesso');

        return mock;
    }

    public static StaticResourceCalloutMock criarMockDePaisNaoEncontrado () {        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('ObterEstadosOmnibeesPaisNaoEncontrado');

        return mock;
    }
}