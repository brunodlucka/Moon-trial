@isTest
public class AdimplenciaControllerTest {

    private static String CONSULTA_FATURAS_SEM_COBRANCAS_ABERTAS = 'GetConsultaAdimplenciaVindi';
    private static String CONSULTA_FATURAS_ABERTAS_CARTAO_CREDITO = 'GetConsultaInadimplenciaCartaoCredito';

    private static void inserirParametroConsultaCobrancaVindi () {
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
    }
    
    private static void falsificarRespostaDoCalloutComoAdimplencia () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        
        mock.setStaticResource(CONSULTA_FATURAS_SEM_COBRANCAS_ABERTAS);
        mock.setStatusCode(200);
        
        Test.setMock(HttpCalloutMock.class, mock);
    }
    
    private static void falsificarRespostaDoCalloutComoInadimplencia () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        
        mock.setStaticResource(CONSULTA_FATURAS_ABERTAS_CARTAO_CREDITO);
        mock.setStatusCode(200);
        
        Test.setMock(HttpCalloutMock.class, mock);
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
        inserirParametroConsultaCobrancaVindi();
        inserirParametroConsultaAdimplenciaDias();
    }
  
    @isTest
    public static void deveObterAdimplente () {
        Account conta = criarConta('1260087');

        insert conta;
        
        falsificarRespostaDoCalloutComoAdimplencia();
        
        definirRequisicaoAtual(criarRequisicaoComIdDaConta(conta.Id));
        
        Test.startTest();
        
        AdimplenciaController.Sucesso resposta = (AdimplenciaController.Sucesso) AdimplenciaController.obterAdimplencia();
        
        Test.stopTest(); 
        
        System.assert(resposta.adimplente, 'O cliente deveria estar adimplente.');
    }
    
    @isTest
    public static void deveObterInadimplente () {
        Account conta = criarConta('1260087');

        insert conta;
        
        falsificarRespostaDoCalloutComoInadimplencia();
        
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
        Account conta = criarConta(null);

        insert conta;

        definirRequisicaoAtual(criarRequisicaoComIdDaConta(conta.Id));
        definirRespostaAtual(criarResposta());
        
        Test.startTest();
        
        AdimplenciaController.Falha resposta = (AdimplenciaController.Falha) AdimplenciaController.obterAdimplencia();
        
        Test.stopTest(); 
        
        System.assertEquals(500, obterCodigoDeStatusDaResposta());
    }
    
    @isTest
    public static void deveObterRespostaDeErroQuandoCalloutDerErro () {
        Account conta = criarConta('1260087');

        insert conta;
        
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