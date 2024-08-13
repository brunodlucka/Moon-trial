@isTest
public class OpenCepCalloutTest {
    @testSetup
    public static void criarDadosTesteConsulta() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'OpenCEP';
        request.Endpoint__c = '/v1/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';        
        request.TimeOut__c = 20000; 
        request.Named_Credential__c = 'OpenCEP';
        insert request;
    }

    @isTest
    public static void consultarCepOpenCEP() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCepResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
            OpenCepCallOut openCEP = new OpenCepCallOut();
            BuscaCepUseCase.Cep response = openCEP.consultar('01001-000');
        Test.stopTest();
     
        System.assertEquals('01001-000', response.cep);
        System.assertEquals('Praça da Sé', response.logradouro);
        System.assertEquals('lado ímpar', response.complemento);
        System.assertEquals('Sé', response.bairro);
        System.assertEquals('São Paulo', response.localidade);
        System.assertEquals('SP', response.uf);
        System.assertEquals('3550308', response.ibge);
    }
}