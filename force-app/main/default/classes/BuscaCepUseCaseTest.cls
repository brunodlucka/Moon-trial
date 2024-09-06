/**
 * @Author: Gabriel Oliveira
 * @Descrição:
 * @Data: 20/09/21
 */

@isTest
public class BuscaCepUseCaseTest {

    @testSetup
    public static void criarDadosTesteConsulta() {
        Request_Parameters__c requestOpenCep = new Request_Parameters__c();
        requestOpenCep.Name = 'OpenCEP';
        requestOpenCep.Endpoint__c = '/v1/';
        requestOpenCep.Content_Type__c = 'Application/json';
        requestOpenCep.Method__c = 'GET';        
        requestOpenCep.TimeOut__c = 20000; 
        requestOpenCep.Named_Credential__c = 'OpenCEP';
        insert requestOpenCep;
    }
    
    @isTest
    public static void consultarCep_OpenCep() {
        BuscaCepUseCase buscaCep = new BuscaCepUseCase(new OpenCepCallout());
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCepResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        BuscaCepUseCase.Cep response = buscaCep.consultar('01001-000');
        Test.stopTest();
     
        System.assertEquals('01001-000', response.cep);
        System.assertEquals('Praça da Sé', response.logradouro);
        //System.assertEquals('lado ímpar', response.complemento);
        System.assertEquals('Sé', response.bairro);
        System.assertEquals('São Paulo', response.localidade);
        System.assertEquals('SP', response.uf);
        System.assertEquals('3550308', response.ibge);
    }

    @isTest
    public static void consultarCepInvalido_OpenCep() {
        BuscaCepUseCase buscaCep = new BuscaCepUseCase(new OpenCepCallout());

        try {
            BuscaCepUseCase.Cep response = buscaCep.consultar('00000-00');

        } catch (Exception e) {
            System.debug(e.getMessage());
            System.assert(e.getMessage().contains(BuscaCepUseCase.CEP_INVALIDO));
        }
    }

    @isTest
    public static void consultarCep_OpenCep_FalhaDeRequisicao() {
        BuscaCepUseCase buscaCep = new BuscaCepUseCase(new OpenCepCallout());
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCepInvalidoResource');
        mock.setStatusCode(500);

        Test.setMock(HttpCalloutMock.class, mock);

        try {
            Test.startTest();
            BuscaCepUseCase.Cep response = buscaCep.consultar('01001-000');
            Test.stopTest();

        } catch (Exception e) {
            System.assert(e.getMessage().contains('"erro": true'));
        }
    }

    @isTest
    public static void consultarCepInvalidoRetorno_OpenCep() {
        BuscaCepUseCase buscaCep = new BuscaCepUseCase(new OpenCepCallout());
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCepInvalidoResource');
        mock.setStatusCode(200);

        Test.setMock(HttpCalloutMock.class, mock);

        try {
            Test.startTest();
            BuscaCepUseCase.Cep response = buscaCep.consultar('00000-000');
            Test.stopTest();

        } catch (Exception e) {
            System.debug(e.getMessage());
            System.assert(e.getMessage().contains(BuscaCepUseCase.CEP_INVALIDO));
        }
    }

}