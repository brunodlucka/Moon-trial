@isTest
public class ControleAdimplenciaVindiUseCaseTest {
    
    @TestSetup
    public static void criarDados() {
        inserirParametroConsultaCobrancaVindi();
        inserirParametroConsultaAdimplenciaDias();

        Account conta = TestUtils.criarConta(true);
    }

    @isTest
    public static void consultarClienteInadimplentePeloIdVindiTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '5849059';
        update conta;

        criarMockDeInadimplencia('GetConsultaInadimplenciaVindi');

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void consultarClienteInadimplentePeloIdDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '5849059';
        update conta;

        criarMockDeInadimplencia('GetConsultaInadimplenciaVindi');

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultarPeloIdDaConta(conta.Id);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void consultarClienteAdimplentePeloIdVindiTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        criarMockDeAdimplencia();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void consultarClienteAdimplentePeloIdDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        criarMockDeAdimplencia();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultarPeloIdDaConta(conta.Id);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void consultarClienteInadimplenteComCobrancaEmBoletoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1640431';
        update conta;

        criarMockDeInadimplencia('GetConsultaInadimplenciaBoletoVindi');

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultarPeloIdDaConta(conta.Id);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void consultarClienteInadimplenteComCobrancaEmDebitoEmContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1640431';
        update conta;

        criarMockDeInadimplencia('GetConsultaInadimplenciaDebitoVindi');

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultarPeloIdDaConta(conta.Id);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }


    // Métodos auxiliares
    private static void inserirParametroConsultaCobrancaVindi() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaCobrancaVindi';
        request.Endpoint__c = '/charges/';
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
    }

    private static void criarMockDeAdimplencia() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetConsultaAdimplenciaVindi');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);
    }

    private static void criarMockDeInadimplencia(String recurso) {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource(recurso);
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);
    }
}