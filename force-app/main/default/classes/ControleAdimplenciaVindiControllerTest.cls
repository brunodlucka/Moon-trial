@isTest
public class ControleAdimplenciaVindiControllerTest {    
    private static void inserirParametroConsultaCobrancaVindi() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        
        insert request;

    }

    private static void inserirParametroConsultaAdimplenciaDias () {
        Empresa__c empresa = new Empresa__c();

        empresa.Name = 'ConsultaAdimplenciaDias';
        empresa.Valor__c = '3';

        insert empresa;
        
        empresa = new Empresa__c();
        empresa.Name = 'ConsultaHorasCompensacaoBancaria';
        empresa.Valor__c = '48';
        insert empresa;
    }

    @testSetup
    public static void consultarAdimplenciaVindi() {
        inserirParametroConsultaCobrancaVindi();
        inserirParametroConsultaAdimplenciaDias();

        Account conta = TestUtils.criarConta(true);
    }

    @isTest
    public static void clienteInadimplenteTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '5849059';
        update conta;
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        List<String> listaId = new List<String>();
        listaId.add(conta.Id_Vindi__c);

        Test.startTest();
        List<ControleAdimplenciaVindiController.AdimplenciaFlow> resposta = ControleAdimplenciaVindiController.consultaAdimplencia(listaId);
        Test.stopTest();
        System.assertEquals(false, resposta[0].isAdimplente);
    }

    @isTest
    public static void clienteAdimplenteTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsEmpty');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        List<String> listaId = new List<String>();
        listaId.add(conta.Id_Vindi__c);

        Test.startTest();
        List<ControleAdimplenciaVindiController.AdimplenciaFlow> resposta = ControleAdimplenciaVindiController.consultaAdimplencia(listaId);
        Test.stopTest();
        System.assertEquals(true, resposta[0].isAdimplente);
    }

    @IsTest
    public static void excecaoConsutaAdimplenciaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283f28';
        update conta;
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStatusCode(500);
        Test.setMock(HttpCalloutMock.class, mock);

        List<String> listaId = new List<String>();
        listaId.add(conta.Id_Vindi__c);

        List<ControleAdimplenciaVindiController.AdimplenciaFlow> resposta = ControleAdimplenciaVindiController.consultaAdimplencia(listaId);

        List<Log__c> logs = [SELECT Id FROM Log__c];
        System.assertEquals(1, logs.size());
    }

}