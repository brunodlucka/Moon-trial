@isTest
public class AdimplenciaControllerTest {

    private static void inserirParametrosEmpresa () {
        Empresa__c consultaAdimplenciaDias = new Empresa__c();

        consultaAdimplenciaDias.Name = 'ConsultaAdimplenciaDias';
        consultaAdimplenciaDias.Valor__c = '3';

        insert consultaAdimplenciaDias;

        
        Empresa__c consultaHorasCompensacaoBancaria = new Empresa__c();
        consultaHorasCompensacaoBancaria.Name = 'ConsultaHorasCompensacaoBancaria';
        consultaHorasCompensacaoBancaria.Valor__c = '48';
        insert consultaHorasCompensacaoBancaria;
    }
    
    private static void falsificarRespostaDoCalloutComoErro () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        
        mock.setStaticResource('GetChargesInternalServerError');
        mock.setStatusCode(500);
        
        Test.setMock(HttpCalloutMock.class, mock);
    }
    
    private static Account criarConta (String idVindi) {
        Account conta  = TestUtils.criarConta(false);
        
        conta.Name = 'João da Silva';
        conta.Celular__c = '11999887766';
        conta.Id_Vindi__c = idVindi;
        
        return conta;
    }
    
    private static RestRequest criarRequisicaoComIdDaConta (String idDaConta) {
        RestRequest requisicao = new RestRequest();
        
        requisicao.params.put('conta', idDaConta);
        
        return requisicao;
    }
    
    private static Integer obterCodigoDeStatusDaResposta () {
        return RestContext.response.statusCode;
    }

    private static RestResponse criarResposta () {
        RestResponse resposta = new RestResponse();

        return resposta;
    }
    
    private static void definirRequisicaoAtual (RestRequest requisicao) {
        RestContext.request = requisicao;
    }
    
    private static void definirRespostaAtual (RestResponse resposta) {
        RestContext.response = resposta;
    }
    
    @testSetup
    private static void setup () {

        FaturaVindiCalloutBuilderTest.setupMockInitializer();
        Account conta = TestUtils.criarConta(true);
        conta.Id_Vindi__c = '1283328';
        conta.Name = 'Cliente Teste';
        update conta;

        inserirParametrosEmpresa();
    }
  
    @isTest
    public static void deveObterAdimplente () {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataOndeClienteEstaAdimplente = ((Datetime)Date.today().addDays(2))
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankDebit(VindiUtils.BRADESCO_CODE, 'Débito em conta Bradesco')
            .hasDueAt(dataOndeClienteEstaAdimplente).hasPeriod(FaturaVindiCalloutBuilderTest.declarePeriodDataBuilder())
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        definirRequisicaoAtual(criarRequisicaoComIdDaConta(conta.Id));
        
        Test.startTest();
        
        AdimplenciaController.Sucesso resposta = (AdimplenciaController.Sucesso) AdimplenciaController.obterAdimplencia();
        
        Test.stopTest(); 
        
        System.assert(resposta.adimplente, 'O cliente deveria estar adimplente.');
    }
    
    @isTest
    public static void deveObterInadimplente () {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataForaPrazoCompensacao = ((Datetime)Date.today())
        .addDays(-3)
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankDebit(VindiUtils.BRADESCO_CODE, 'Débito em conta Bradesco')
            .hasDueAt(dataForaPrazoCompensacao)
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        definirRequisicaoAtual(criarRequisicaoComIdDaConta(conta.Id));
        
        Test.startTest();
        
        AdimplenciaController.Sucesso resposta = (AdimplenciaController.Sucesso) AdimplenciaController.obterAdimplencia();
        
        Test.stopTest(); 
        
        System.assert(!resposta.adimplente, 'O cliente deveria estar inadimplente.');
    }
    
    @isTest
    public static void deveObterRespostaDeErroQuandoIdDaContaForInexistente () {        
        definirRequisicaoAtual(criarRequisicaoComIdDaConta('00104000017ixmpBBC'));
        definirRespostaAtual(criarResposta());
        
        Test.startTest();
        
        AdimplenciaController.Falha resposta = (AdimplenciaController.Falha) AdimplenciaController.obterAdimplencia();
        
        Test.stopTest(); 
        
        System.assertEquals(404, obterCodigoDeStatusDaResposta());
    }

    @isTest
    public static void deveObterRespostaDeErroQuandoIdDaVindForNulo () {        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = null;
        update conta;

        definirRequisicaoAtual(criarRequisicaoComIdDaConta(conta.Id));
        definirRespostaAtual(criarResposta());
        
        Test.startTest();
        
        AdimplenciaController.Falha resposta = (AdimplenciaController.Falha) AdimplenciaController.obterAdimplencia();
        
        Test.stopTest(); 
        
        System.assertEquals(500, obterCodigoDeStatusDaResposta());
    }
    
    @isTest
    public static void deveObterRespostaDeErroQuandoCalloutDerErro () {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        
        falsificarRespostaDoCalloutComoErro();
        
        definirRequisicaoAtual(criarRequisicaoComIdDaConta(conta.Id));
        definirRespostaAtual(criarResposta());
        
        Test.startTest();
        
        AdimplenciaController.Falha resposta = (AdimplenciaController.Falha) AdimplenciaController.obterAdimplencia();
        
        Test.stopTest(); 
        
        System.assertEquals(500, obterCodigoDeStatusDaResposta());
    }

    @isTest
    public static void deveObterRespostaDeErroQuandoIdDaContaForNulo () {        
        definirRequisicaoAtual(criarRequisicaoComIdDaConta(null));
        definirRespostaAtual(criarResposta());
        
        Test.startTest();
        
        AdimplenciaController.Falha resposta = (AdimplenciaController.Falha) AdimplenciaController.obterAdimplencia();
        
        Test.stopTest(); 
        
        System.assertEquals(400, obterCodigoDeStatusDaResposta());
    }
}