@isTest
public class ControleAdimplenciaVindiUseCaseTest {
    
    
    private static String CONSULTA_FATURAS_SEM_COBRANCAS_ABERTAS = 'GetConsultaAdimplenciaVindi';
    private static String CONSULTA_FATURAS_ABERTAS_CARTAO_CREDITO = 'GetConsultaInadimplenciaCartaoCredito';
    private static String CONSULTA_FATURAS_ABERTAS_DEBITO_CONTA = 'GetConsultaInadimplenciaDebitoEmConta';
    private static String CONSULTA_FATURAS_ABERTAS_BOLETO = 'GetConsultaInadimplenciaBoletoVindi';
    private static String CONSULTA_FATURAS_ABERTAS_COM_REEMISAO_FATURA= 'GetConsultaInadimplenciaComFaturaGeradaEmPeriodoPassado';
    private static String CONSULTA_FATURAS_ABERTAS_COM_REEMISAO_COBRANCA= 'GetConsultaInadimplenciaComReemisaoBoleto';

    @TestSetup
    public static void criarDados() {
        inserirParametroConsultaCobrancaVindi();
        inserirParametroConsultaAdimplenciaDias();

        Account conta = TestUtils.criarConta(true);
    }

    
    @isTest
    public static void clienteDeveSerAdimplenteSeNenhumaFaturaEstiverAberta() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_SEM_COBRANCAS_ABERTAS);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(DateTime.now()).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void clienteDeveSerInadimplenteSeFaturaSePossuirUmaOuMaisFaturasEmCartaoDeCreditoAbertas() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_CARTAO_CREDITO);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(DateTime.now()).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void clienteDeveSerAdimplenteSePossuirFaturaEmDebitoEmContaAbertaDentroDoLimiteDeVencimento() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        Datetime dataOndeClienteEstaAdimplente = (Datetime)JSON.deserialize('"2023-12-27T23:59:59Z"', Datetime.class);

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_DEBITO_CONTA);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(dataOndeClienteEstaAdimplente).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }


    @isTest
    public static void clienteDeveSerAdimplenteSePossuirFaturaEmDebitoEmContaAbertaDentroDoPrazoDeCompensacaoBancaria() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        Datetime dataOndeClienteEstaAdimplente = ((Datetime)JSON.deserialize('"2023-12-27T23:59:59Z"', Datetime.class)).addHours(47);

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_DEBITO_CONTA);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(dataOndeClienteEstaAdimplente).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }


    @isTest
    public static void clienteDeveSerInadimplenteSePossuirFaturaEmDebitoEmContaAbertaForadoPrazoDeCompensacaoBancaria() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1283328';
        update conta;

        Datetime dataOndeClienteEstaInadimplente = ((Datetime)JSON.deserialize('"2023-12-27T23:59:59Z"', Datetime.class)).addHours(49);

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_DEBITO_CONTA);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(dataOndeClienteEstaInadimplente).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }


    @isTest
    public static void clienteDeveSerAdimplenteSePossuirFaturaAbertaComPrimeiraCobrancaEmBoletoDentroDoLimiteDeVencimento() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1852164';
        update conta;

        Datetime dataOndeClienteEstaAdimplente = (Datetime)JSON.deserialize('"2023-12-26T23:59:59Z"', Datetime.class);

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_BOLETO);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(dataOndeClienteEstaAdimplente).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void clienteDeveSerAdimplenteSePossuirFaturaAbertaComPrimeiraCobrancaEmBoletoDentroDoPrazoDeCompensacaoBancaria() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1852164';
        update conta;

        Datetime dataOndeClienteEstaAdimplente = ((Datetime)JSON.deserialize('"2023-12-26T23:59:59Z"', Datetime.class)).addHours(47);

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_BOLETO);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(dataOndeClienteEstaAdimplente).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void clienteDeveSerInadimplenteSePossuirFaturaAbertaComPrimeiraCobrancaEmBoletoForadoPrazoDeCompensacaoBancaria() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1852164';
        update conta;

        Datetime dataOndeClienteEstaInadimplente = ((Datetime)JSON.deserialize('"2023-12-26T23:59:59Z"', Datetime.class)).addHours(49);

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_BOLETO);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(dataOndeClienteEstaInadimplente).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void clienteDeveSerInadimplenteMesmoSePossuirReemissaodeFatura() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1852164';
        update conta;

        Datetime dataOndeClienteEstaInadimplente = ((Datetime)JSON.deserialize('"2023-12-27T23:59:59Z"', Datetime.class)).addHours(49);

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_COM_REEMISAO_FATURA);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(dataOndeClienteEstaInadimplente).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void clienteDeveSerInadimplenteMesmoSePossuirReemissaoDeCobrancaEmBoleto() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '1852164';
        update conta;

        Datetime dataOndeClienteEstaInadimplente = ((Datetime)JSON.deserialize('"2023-12-27T23:59:59Z"', Datetime.class)).addHours(49);

        criarMockConsultaFaturasAbertas(CONSULTA_FATURAS_ABERTAS_COM_REEMISAO_COBRANCA);

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase(dataOndeClienteEstaInadimplente).consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    // Métodos auxiliares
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
        empresa.Name = 'ConsultaHorasCompensacaoBancaria';
        empresa.Valor__c = '48';
        insert empresa;
    }

    private static void criarMockConsultaFaturasAbertas(String recurso) {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource(recurso);
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);
    }
}