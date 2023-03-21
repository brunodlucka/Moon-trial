@IsTest
public class EnvioDeBoletosControllerTest {
    private static String obterIdDaVindiInexistente () {
        return '1145125';
    }

    private static String obterIdDeCobrancaVindiInexistente () {
        return '5849059';
    }

    private static String obterIdExternoDoAssunto () {
        return 'AS-0031';
    }

    public static void inserirParametrosDeConsultaDeCobranca () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.Name = 'ConsultaCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        insert request;
    }

    public static void inserirParametrosDeReemissaoDeCobranca () {
        Request_Parameters__c request = new Request_Parameters__c();

        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        insert request;
    }

    public static void inserirParametroConsultaAdimplenciaDias () {
        Empresa__c empresa = new Empresa__c();

        empresa.Name = 'ConsultaAdimplenciaDias';
        empresa.Valor__c = '3';

        insert empresa;
    }

    public static void falsificarRespostaDeCallouts (
        String idVindi, String idDeCobranca
    ) {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock getChargesMock = new StaticResourceCalloutMock();
        StaticResourceCalloutMock chargeReissueMock = new StaticResourceCalloutMock();

        getChargesMock.setStatusCode(200);
        getChargesMock.setStaticResource('GetConsultaInadimplenciaVindi');

        chargeReissueMock.setStatusCode(200);
        chargeReissueMock.setStaticResource('PostReissueResource');

        mock.addRequestMock('callout:Vindi/charges/?query=' + CobrancaVindiCallout.montarQueryDeCobrancasAbertas(idVindi), getChargesMock);

        mock.addRequestMock('callout:Vindi/charges/' + idDeCobranca + '/reissue', chargeReissueMock);

        Test.setMock(HttpCalloutMock.class, mock);
    }

    public static void falsificarRespostaDeCobrancasComoErro () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStaticResource('GetChargesInternalServerError');
        mock.setStatusCode(500);

        Test.setMock(HttpCalloutMock.class, mock);
    }

    private static Account criarConta (String email, String idVindi) {
        Account conta = TestUtils.criarConta(false);
        
        conta.Name = 'João da Silva';
        conta.Celular__c = '11988776655';

        conta.Email__c = email;
        conta.Id_Vindi__c = idVindi;
        
        return conta;
    }

    private static Protocolo__c criarProtocolo (Id idDaConta) {
        Protocolo__c protocolo = new Protocolo__c();

        protocolo.Origem__c = 'Telefonia';
        protocolo.Segmentacao_URA__c = 'Central de atendimento';

        protocolo.Conta__c = idDaConta;

        return protocolo;
    }

    private static Administracao_de_Assuntos__c criarAssunto (String idExterno) {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();

        assunto.Name = 'Emissão de Boleto';

        assunto.Segmentacao_URA__c = 'Ouvidoria';
        assunto.Status_inicial__c = 'Finalizado';

        assunto.Id_Externo__c = idExterno;

        return assunto;
    }

    private static RestRequest criarRequisicao (String idDaConta, String idDoProtocolo) {
        RestRequest requisicao = new RestRequest();
        
        requisicao.params.put('conta', idDaConta);
        requisicao.params.put('protocolo', idDoProtocolo);
        
        return requisicao;
    }

    private static Restresponse criarResposta () {
        RestResponse resposta = new RestResponse();

        resposta.statusCode = 200;

        return resposta;
    }
    
    private static void definirRequisicaoAtual (RestRequest requisicao) {
        RestContext.request = requisicao;
    }

    private static void definirRespostaAtual (RestResponse resposta) {
        RestContext.response = resposta;
    }
        
    private static Integer obterCodigoDeStatusDaRespostaAtual () {
        return RestContext.response.statusCode;
    }

    @TestSetup
    static void configurarParametros () {
        inserirParametrosDeConsultaDeCobranca();
        inserirParametrosDeReemissaoDeCobranca();
        inserirParametroConsultaAdimplenciaDias();
    }

    private static void configurarCenarioDeDadosValido () {
        String emailDaConta = 'joaodasilva@empresa.com.br';

        String idExternoDoAssunto = obterIdExternoDoAssunto();
        String idDaVindiInexistente = obterIdDaVindiInexistente();

        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;

        Account conta = criarConta(emailDaConta, idDaVindiInexistente);

        insert conta;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;
    }

    private static void configurarCenarioValido () {
        configurarCenarioDeDadosValido();
        
        String idDaVindiInexistente = obterIdDaVindiInexistente();
        String idDeCobrancaVindiInexistente = obterIdDeCobrancaVindiInexistente();

        falsificarRespostaDeCallouts(
            idDaVindiInexistente,
            idDeCobrancaVindiInexistente
        );

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        definirRequisicaoAtual(criarRequisicao(conta.Id, protocolo.Id));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroContaNulo () {
        configurarCenarioDeDadosValido();

        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        definirRequisicaoAtual(criarRequisicao(null, protocolo.Id));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroContaVazio () {
        configurarCenarioDeDadosValido();

        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        definirRequisicaoAtual(criarRequisicao('', protocolo.Id));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroContaInexistente () {
        configurarCenarioDeDadosValido();

        String idDaContaInexistente = '00104000013AaJOBB1';
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        definirRequisicaoAtual(criarRequisicao(idDaContaInexistente, protocolo.Id));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroProtocoloNulo () {
        configurarCenarioDeDadosValido();

        Account conta = [SELECT Id FROM Account];

        definirRequisicaoAtual(criarRequisicao(conta.Id, null));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroProtocoloVazio () {
        configurarCenarioDeDadosValido();

        Account conta = [SELECT Id FROM Account];

        definirRequisicaoAtual(criarRequisicao(conta.Id, ''));
        definirRespostaAtual(criarResposta());
    }

    private static void configurarCenarioComParametroProtocoloInexistente () {
        configurarCenarioDeDadosValido();

        String idDoProtocoloInexistente = 'a1a040000014QfnBBF';
        Account conta = [SELECT Id FROM Account];

        definirRequisicaoAtual(criarRequisicao(conta.Id, idDoProtocoloInexistente));
        definirRespostaAtual(criarResposta());
    }

    @IsTest
    public static void deveObterSucesso () {
        configurarCenarioValido();

        Test.startTest();

        EnvioDeBoletosController.Resposta resposta = EnvioDeBoletosController.enviar();

        Test.stopTest();

        System.assert(resposta instanceof EnvioDeBoletosController.Sucesso);
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual());
    }

    @IsTest
    public static void deveEnviarEmail () {
        configurarCenarioValido();

        Test.startTest();

        EnvioDeBoletosController.Resposta resposta = EnvioDeBoletosController.enviar();

        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();

        Test.stopTest();

        System.assertEquals(1, quantidadeDeEmailsEnviados);
    }

    @IsTest()
    public static void deveObterFalhaQuandoParametroContaForNulo () {
        configurarCenarioComParametroContaNulo();

        Test.startTest();

        EnvioDeBoletosController.Resposta resposta = EnvioDeBoletosController.enviar();

        Test.stopTest();

        System.assert(resposta instanceof EnvioDeBoletosController.Falha);
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual());
    }

    @IsTest()
    public static void deveObterFalhaQuandoParametroContaForVazio () {
        configurarCenarioComParametroContaVazio();

        Test.startTest();

        EnvioDeBoletosController.Resposta resposta = EnvioDeBoletosController.enviar();

        Test.stopTest();

        System.assert(resposta instanceof EnvioDeBoletosController.Falha);
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual());
    }

    @IsTest()
    public static void deveObterFalhaQuandoParametroContaForInexistente () {
        configurarCenarioComParametroContaInexistente();

        Test.startTest();

        EnvioDeBoletosController.Resposta resposta = EnvioDeBoletosController.enviar();

        Test.stopTest();

        System.assert(resposta instanceof EnvioDeBoletosController.Falha);
        System.assertEquals(500, obterCodigoDeStatusDaRespostaAtual());
    }


    @IsTest()
    public static void deveObterFalhaQuandoParametroProtocoloForNulo () {
        configurarCenarioComParametroProtocoloNulo();

        Test.startTest();

        EnvioDeBoletosController.Resposta resposta = EnvioDeBoletosController.enviar();

        Test.stopTest();

        System.assert(resposta instanceof EnvioDeBoletosController.Falha);
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual());
    }

    @IsTest()
    public static void deveObterFalhaQuandoParametroProtocoloForVazio () {
        configurarCenarioComParametroProtocoloVazio();

        Test.startTest();

        EnvioDeBoletosController.Resposta resposta = EnvioDeBoletosController.enviar();

        Test.stopTest();

        System.assert(resposta instanceof EnvioDeBoletosController.Falha);
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual());
    }

    @IsTest()
    public static void deveObterFalhaQuandoParametroProtocoloForInexistente () {
        configurarCenarioComParametroProtocoloInexistente();

        Test.startTest();

        EnvioDeBoletosController.Resposta resposta = EnvioDeBoletosController.enviar();

        Test.stopTest();

        System.assert(resposta instanceof EnvioDeBoletosController.Falha);
        System.assertEquals(500, obterCodigoDeStatusDaRespostaAtual());
    }
}