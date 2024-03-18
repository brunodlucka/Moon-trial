@isTest
public class ControleAdimpVindiBotControllerTest {

    @TestSetup
    public static void criarDadosTest() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'ConsultaAdimplenciaDias';
        empresa.Valor__c = '3';
        insert empresa;

        empresa = new Empresa__c();
        empresa.Name = 'ConsultaHorasCompensacaoBancaria';
        empresa.Valor__c = '48';
        insert empresa;

        Account conta = TestUtils.criarConta(true);
    }

    @isTest
    public static void clienteInadimplenteTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1270757';
        update conta;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        ControleAdimplenciaVindiBotController.BotInputs input = new ControleAdimplenciaVindiBotController.BotInputs();
        input.idConta = conta.Id;
        List<ControleAdimplenciaVindiBotController.BotOutputs> outputs = ControleAdimplenciaVindiBotController.iniciar(new List<ControleAdimplenciaVindiBotController.BotInputs> { input });
        Test.stopTest();

        System.debug('DEBUG LB >>> ' + JSON.serialize([SELECT Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO ORDER BY Name DESC]));

        System.assertEquals(false, outputs[0].isAdimplente, 'O cliente deveria ser inadimplente');
    }

    @isTest
    public static void clientAdimplenteTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1260087';
        update conta;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsEmpty');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        ControleAdimplenciaVindiBotController.BotInputs input = new ControleAdimplenciaVindiBotController.BotInputs();
        input.idConta = conta.Id;
        List<ControleAdimplenciaVindiBotController.BotOutputs> outputs = ControleAdimplenciaVindiBotController.iniciar(new List<ControleAdimplenciaVindiBotController.BotInputs> { input });
        Test.stopTest();

        System.debug('DEBUG LB >>> ' + JSON.serialize([SELECT Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO ORDER BY Name DESC]));

        System.assertEquals(true, outputs[0].isAdimplente, 'O cliente deveria ser adimplente');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283f28';
        update conta;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        ControleAdimplenciaVindiBotController.BotInputs input = new ControleAdimplenciaVindiBotController.BotInputs();
        input.idConta = conta.Id;
        List<ControleAdimplenciaVindiBotController.BotOutputs> outputs = ControleAdimplenciaVindiBotController.iniciar(new List<ControleAdimplenciaVindiBotController.BotInputs> { input });
        Test.stopTest();

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}