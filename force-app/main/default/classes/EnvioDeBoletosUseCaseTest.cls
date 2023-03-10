@IsTest
public class EnvioDeBoletosUseCaseTest {
    private static final String EMAIL = 'joaodasilva@empresa.com.br';

    private static final String ID_VINDI = '1145125';
    private static final String ID_DE_COBRANCA = '5849059';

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

    private static Account criarConta (String email, String idVindi) {
        Account conta = TestUtils.criarConta(false);
        
        conta.Name = 'João da Silva';
        conta.Celular__c = '11999887766';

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

        assunto.Name = 'Emissão de boleto';
        
        assunto.Segmentacao_URA__c = 'Ouvidoria';
        assunto.Status_inicial__c = 'Finalizado';

        assunto.Id_externo__c = idExterno;

        return assunto;
    }

    private static Case obterCaso () {
        return [
            SELECT
                Id,
                Status,
                Priority,
                AccountId,
                Origem__c,
                Assunto__c,
                Protocolo__c,
                Categoria__c,
                Tipo_de_atendimento__c
            FROM Case
        ];
    }

    @TestSetup
    private static void configurarCenarios () {
        inserirParametrosDeConsultaDeCobranca();
        inserirParametrosDeReemissaoDeCobranca();
        inserirParametroConsultaAdimplenciaDias();
    }

    private static void configurarCenarioValido () {
        String idExternoDoAssunto = obterIdExternoDoAssunto();

        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;
        
        Account conta = criarConta(EMAIL, ID_VINDI);

        insert conta;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;

        falsificarRespostaDeCallouts(ID_VINDI, ID_DE_COBRANCA);
    }

    private static void configurarCenarioComContaSemIdVindi () {
        String idExternoDoAssunto = obterIdExternoDoAssunto();
        
        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;
        
        Account conta = criarConta(EMAIL, null);

        insert conta;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;

        falsificarRespostaDeCallouts(ID_VINDI, ID_DE_COBRANCA);
    }

    private static void configurarCenarioComContaSemEmail () {
        String idExternoDoAssunto = obterIdExternoDoAssunto();
        
        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;
        
        Account conta = criarConta(null, ID_VINDI);

        insert conta;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;

        falsificarRespostaDeCallouts(ID_VINDI, ID_DE_COBRANCA);
    }

    private static void configurarCenarioSemConta () {
        String idExternoDoAssunto = obterIdExternoDoAssunto();
        
        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;

        Protocolo__c protocolo = criarProtocolo(null);

        insert protocolo;

        falsificarRespostaDeCallouts(ID_VINDI, ID_DE_COBRANCA);
    }

    private static void configurarCenarioSemProtocolo () {
        String idExternoDoAssunto = obterIdExternoDoAssunto();
        
        Administracao_de_Assuntos__c assunto = criarAssunto(idExternoDoAssunto);

        insert assunto;
        
        Account conta = criarConta(EMAIL, ID_VINDI);

        insert conta;

        falsificarRespostaDeCallouts(ID_VINDI, ID_DE_COBRANCA);
    }

    private static void configurarCenarioSemAssunto () {
        Account conta = criarConta(EMAIL, ID_VINDI);

        insert conta;

        Protocolo__c protocolo = criarProtocolo(conta.Id);

        insert protocolo;

        falsificarRespostaDeCallouts(ID_VINDI, ID_DE_COBRANCA);
    }

    @IsTest
    public static void deveEnviarEmail () {
        configurarCenarioValido();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];     

        EnvioDeBoletosUseCase envioDeBoletosUseCase = new EnvioDeBoletosUseCase();

        Test.startTest();

        envioDeBoletosUseCase.executar(conta.Id, protocolo.Id);

        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();

        Test.stopTest();

        System.assertEquals(1, quantidadeDeEmailsEnviados);
    }

    @IsTest
    public static void deveCriarCasoDeAtendimento () {
        configurarCenarioValido();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];
        Administracao_de_Assuntos__c assunto = [SELECT Id FROM Administracao_de_Assuntos__c];

        EnvioDeBoletosUseCase envioDeBoletosUseCase = new EnvioDeBoletosUseCase();

        Test.startTest();

        envioDeBoletosUseCase.executar(conta.Id, protocolo.Id);

        Test.stopTest();

        Case caso = obterCaso();

        System.assertEquals(caso.Priority, 'Baixa');
        System.assertEquals(caso.Status, 'Finalizado');
        System.assertEquals(caso.Origem__c, 'Telefonia');
        System.assertEquals(caso.Categoria__c, 'Solicitação');
        System.assertEquals(caso.Tipo_de_atendimento__c, 'Receptivo');

        System.assertEquals(caso.AccountId, conta.Id);
        System.assertEquals(caso.Protocolo__c, protocolo.Id);
        System.assertEquals(caso.Assunto__c, assunto.Id);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoContaNaoForEncontrada () {
        configurarCenarioSemConta();

        Id idDeContaFalso = '0030400000RjJvlAAG';
        
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        EnvioDeBoletosUseCase envioDeBoletosUseCase = new EnvioDeBoletosUseCase();

        Boolean excecaoFoiLancada = false;

        Test.startTest();

        try {
            envioDeBoletosUseCase.executar(idDeContaFalso, protocolo.Id);
        } catch (EnvioDeBoletosUseCase.ContaNaoEncontradaException ex) {
            excecaoFoiLancada = true;
        }

        Test.stopTest();

        System.assert(excecaoFoiLancada);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoContaNaoTiverIdVindi () {
        configurarCenarioComContaSemIdVindi();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        EnvioDeBoletosUseCase envioDeBoletosUseCase = new EnvioDeBoletosUseCase();

        Test.startTest();

        Boolean excecaoFoiLancada = false;

        try {
            envioDeBoletosUseCase.executar(conta.Id, protocolo.Id);
        } catch (EnvioDeBoletosUseCase.ContaSemIdVindiException ex) {
            excecaoFoiLancada = true;
        }

        Test.stopTest();

        System.assert(excecaoFoiLancada);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoContaNaoTiverEmail () {
        configurarCenarioComContaSemEmail();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        EnvioDeBoletosUseCase envioDeBoletosUseCase = new EnvioDeBoletosUseCase();

        Test.startTest();

        Boolean excecaoFoiLancada = false;

        try {
            envioDeBoletosUseCase.executar(conta.Id, protocolo.Id);
        } catch (EnvioDeBoletosUseCase.ContaSemEmailException ex) {
            excecaoFoiLancada = true;
        }

        Test.stopTest();

        System.assert(excecaoFoiLancada);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoAssuntoNaoForEncontrado () {
        configurarCenarioSemAssunto();

        Account conta = [SELECT Id FROM Account];
        Protocolo__c protocolo = [SELECT Id FROM Protocolo__c];

        EnvioDeBoletosUseCase envioDeBoletosUseCase = new EnvioDeBoletosUseCase();

        Test.startTest();

        Boolean excecaoFoiLancada = false;

        try {
            envioDeBoletosUseCase.executar(conta.Id, protocolo.Id);
        } catch (EnvioDeBoletosUseCase.AssuntoNaoEncontradoException ex) {
            excecaoFoiLancada = true;
        }

        Test.stopTest();

        System.assert(excecaoFoiLancada);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoProtocoloNaoExistir () {
        configurarCenarioSemProtocolo();

        Id idDeProtocoloFalso = 'a1a040000014QfnAAF';

        Account conta = [SELECT Id FROM Account];

        EnvioDeBoletosUseCase envioDeBoletosUseCase = new EnvioDeBoletosUseCase();

        Boolean excecaoFoiLancada = false;

        Test.startTest();

        try {
            envioDeBoletosUseCase.executar(conta.Id, idDeProtocoloFalso);
        } catch (EnvioDeBoletosUseCase.CasoNaoInseridoException ex) {
            excecaoFoiLancada = true;
        }

        Test.stopTest();

        System.assert(excecaoFoiLancada);
    }
}