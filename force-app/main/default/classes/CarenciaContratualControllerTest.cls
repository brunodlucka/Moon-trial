@isTest
public class CarenciaContratualControllerTest {

    @TestSetup
    static void setup() {
        Account conta = TestUtils.criarConta(true);
		TestUtils.criarContratoPai(conta, true);
        Asset asset = new Asset();
        asset.Name = 'Diária - Ideal Triplo';
        asset.Status = AssetPickListsValues.INDISPONIVEL;
        asset.AccountId = conta.Id;
        insert asset;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
    }

    @isTest
    public static void clienteQueCumpriuACarenciaDeveTerFlagDeCumprimentoSelecionadaNoContratoTest() {
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contratoPai.Carencia__c = '1 Parcela';
        update contratoPai;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        CarenciaContratualController.CarenciaFlow retorno = CarenciaContratualController.iniciar(new List<String>{contratoPai.Id}).get(0);
        Test.stopTest();
        System.assertEquals(true, retorno.cumpriuCarencia, 'Deveria marcar o campo como verdadeiro');
        Asset asset = [SELECT Status FROM Asset][0];
        System.assertEquals(AssetPickListsValues.DISPONIVEL, asset.Status, 'Deveria estar com o status Disponível');
    }

    @isTest
    public static void clienteQueNaoCumpriuACarenciaNaoDeveTerFlagDeCumprimentoSelecionadaNoContratoTest() {
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contratoPai.Carencia__c = '3 Parcelas';
        update contratoPai;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        CarenciaContratualController.CarenciaFlow retorno = CarenciaContratualController.iniciar(new List<String>{contratoPai.Id}).get(0);
        Test.stopTest();
        System.assertEquals(false, retorno.cumpriuCarencia, 'Deveria marcar o campo como falso');
    }

    @isTest
    public static void contratoPaiSemCarenciaPreenchidaDeverLancarExcecaoEGravarLogTest() {
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        CarenciaContratualController.iniciar(new List<String>{contratoPai.Id});
        Test.stopTest();
        System.assertEquals(1, [SELECT id FROM Log__c].size(), 'Deveria ter gravado 1 Log');
    }
}