@isTest
public class EnvioDeBoletosBotControllerTest {

    private static final String ID_DE_COBRANCA = '5849059';
    
    @TestSetup
    public static void criarDadosTest() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'ReemiteCobrancaVindi';
        request2.Endpoint__c = '/charges/';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c>{request, request2};

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'ConsultaAdimplenciaDias';
        empresa.Valor__c = '3';
        insert empresa;

        Account conta = TestUtils.criarConta(false);
        conta.Id_Vindi__c = '1145125';
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Name = 'Emissão de Boleto';
        assunto.Status_inicial__c = 'Finalizado';
        assunto.Id_externo__c = 'AS-0031';
        insert assunto;
    }

    @isTest
    public static void enviarEmailComBoletosPeloChatbotTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Protocolo__c protocolo = [SELECT Id, Name, Conta__c, Origem__c, Segmentacao_URA__c FROM Protocolo__c];

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock getChargesMock = new StaticResourceCalloutMock();
        getChargesMock.setStatusCode(200);
        getChargesMock.setStaticResource('GetConsultaInadimplenciaVindi');
        multiStaticMock.addRequestMock('callout:Vindi/charges/?query=' + CobrancaVindiCallout.montarQueryDeCobrancasAbertas(conta.Id_Vindi__c), getChargesMock);

        StaticResourceCalloutMock chargeReissueMock = new StaticResourceCalloutMock();
        chargeReissueMock.setStatusCode(200);
        chargeReissueMock.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/' + ID_DE_COBRANCA + '/reissue', chargeReissueMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        EnvioDeBoletosBotController.BotInputs input = new EnvioDeBoletosBotController.BotInputs();
        input.contaId = conta.Id;
        input.protocoloId = protocolo.Id;

        Test.startTest();
        List<EnvioDeBoletosBotController.BotOutputs> outputs = EnvioDeBoletosBotController.iniciar(new List<EnvioDeBoletosBotController.BotInputs>{input});
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        System.assertEquals(true, outputs[0].enviadoComSucesso, 'Deveria ter enviado o email com os boletos');
        System.assertEquals(1, quantidadeDeEmailsEnviados, 'Deveria ter enviado apenas um email');
    }

    @isTest
    public static void campoDeEmailInexistenteNaContaNaoDeveEnviarEmailTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Email__c = null;
        update conta;

        Protocolo__c protocolo = [SELECT Id, Name, Conta__c, Origem__c, Segmentacao_URA__c FROM Protocolo__c];

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock getChargesMock = new StaticResourceCalloutMock();
        getChargesMock.setStatusCode(200);
        getChargesMock.setStaticResource('GetConsultaInadimplenciaVindi');
        multiStaticMock.addRequestMock('callout:Vindi/charges/?query=' + CobrancaVindiCallout.montarQueryDeCobrancasAbertas(conta.Id_Vindi__c), getChargesMock);

        StaticResourceCalloutMock chargeReissueMock = new StaticResourceCalloutMock();
        chargeReissueMock.setStatusCode(200);
        chargeReissueMock.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/' + ID_DE_COBRANCA + '/reissue', chargeReissueMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        EnvioDeBoletosBotController.BotInputs input = new EnvioDeBoletosBotController.BotInputs();
        input.contaId = conta.Id;
        input.protocoloId = protocolo.Id;

        Test.startTest();
        List<EnvioDeBoletosBotController.BotOutputs> outputs = EnvioDeBoletosBotController.iniciar(new List<EnvioDeBoletosBotController.BotInputs>{input});
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        System.assertEquals(false, outputs[0].enviadoComSucesso, 'Não deveria ter enviado nenhum email');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');

        Log__c log = [SELECT Id, Name, Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        Test.startTest();
        List<EnvioDeBoletosBotController.BotOutputs> outputs = EnvioDeBoletosBotController.iniciar(new List<EnvioDeBoletosBotController.BotInputs>());
        Integer quantidadeDeEmailsEnviados = Limits.getEmailInvocations();
        Test.stopTest();

        System.assertEquals(false, outputs[0].enviadoComSucesso, 'Não deveria ter enviado nenhum email');
        System.assertEquals(0, quantidadeDeEmailsEnviados, 'Não deveria ter enviado nenhum email');

        Log__c log = [SELECT Id, Name, Tipo__c, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}