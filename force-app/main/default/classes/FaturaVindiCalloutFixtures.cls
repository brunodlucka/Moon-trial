@IsTest
public class FaturaVindiCalloutFixtures {
    public static Request_Parameters__c criarParametroDeConsultaDeFatura () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        return request;
    }

    public static Request_Parameters__c criarParametroDeCriacaoDeFatura () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.Name = 'CriaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        return request;
    }

    public static Request_Parameters__c criarParametroDeCriacaoDeFaturaNoPeriodo () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.Name = 'CriarFaturaNoPeriodoVindi';
        request.Endpoint__c = '/periods/{id}/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        return request;
    }

    public static Request_Parameters__c criarParametroDeDeletarFatura () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.Name = 'DeletaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        return request;
    }

    public static StaticResourceCalloutMock criarMockEmitirFaturaNoPeriodo () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(201);
        mock.setStaticResource('FaturaEmitidaNoPeriodoVindi');

        return mock;
    }
}