/**
 * @Author: Gabriel Oliveira
 * @Descrição:
 * @Data: 20/09/21
 */

 @isTest
public class BuscaCepControllerTest {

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
    public static void consultarCepValido() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCepResource');

        List<String> listCep = new List<String>();
        listCep.add('01001-000');

        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        List<BuscaCepController.LocalizacaoFlow> responseList = BuscaCepController.consultarCepViaCep(listCep);
        Test.stopTest();
     
        System.assertEquals('Praça da Sé', responseList[0].logradouro);
        System.assertEquals('lado ímpar', responseList[0].complemento);
        System.assertEquals('Sé', responseList[0].bairro);
        System.assertEquals('São Paulo', responseList[0].localidade);
        System.assertEquals('SP', responseList[0].uf);
        System.assertEquals('3550308', responseList[0].ibge);
    }

    @isTest
    public static void consultarCepInvalido() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCepInvalidoResource');

        List<String> listCep = new List<String>();
        listCep.add('00000-000');

        Test.setMock(HttpCalloutMock.class, mock);

        try {
            Test.startTest();
            List<BuscaCepController.LocalizacaoFlow> responseList = BuscaCepController.consultarCepViaCep(listCep);
            Test.stopTest();

        } catch (Exception e) {
            System.assert(e.getMessage().contains(BuscaCepUseCase.CEP_INVALIDO));
        }

    }

}