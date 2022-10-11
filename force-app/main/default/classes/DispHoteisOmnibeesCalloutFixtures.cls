@IsTest
public class DispHoteisOmnibeesCalloutFixtures {
    public static Request_Parameters__c criarConfiguracaoObterDisponibilidadeDeHoteisOmnibees () {
        Request_Parameters__c request = new Request_Parameters__c ();

        request.Name = 'ObterDisponibilidadeDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetHotelAvail';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';

        return request;
    }

    public static Empresa__c criarConfiguracaoEmpresaQuantidadeMaximaDeHoteisPorPagina () {
        Empresa__c configuracao = new Empresa__c();
        configuracao.Name = 'QtdMaximaDeHoteisPorPagina';
        configuracao.Valor__c = '50';

        return configuracao;
    }

    public static HttpCalloutMock criarMockDeSucesso () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('GetHotelAvailResource');

        return mock;
    }

    public static HttpCalloutMock criarMockDeCidadeNaoEncontrada () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('GetHotelAvailCidadeNaoEncontradaResource');
        
        return mock;
    }
}