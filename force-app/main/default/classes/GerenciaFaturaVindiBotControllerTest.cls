@isTest
public class GerenciaFaturaVindiBotControllerTest {

    @TestSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'ReemiteCobrancaVindi';
        request2.Endpoint__c = '/charges';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c>{request, request2};

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'Remetente';
        empresa.Valor__c = 'naoresponda@empresa.com.br';

        Empresa__c empresa2 = new Empresa__c();
        empresa2.Name = 'AssuntoDoEmailDeBoletos';
        empresa2.Valor__c = '[Montreal Viagens] Segunda via de boleto';
        
        Empresa__c empresa3 = new Empresa__c();
        empresa3.Name = 'AssuntoEmailExtratoFinanceiro';
        empresa3.Valor__c = '[Montreal Viagens] Extrato financeiro';

        // Utilizado na GerenciaFaturaVindiUseCase que é chamada pela Controller testada nesta classe de teste
        Empresa__c empresa4 = new Empresa__c();
        empresa4.Name = 'ConsultaAdimplenciaDias'; 
        empresa4.Valor__c = '3';

        insert new List<Empresa__c>{empresa, empresa2, empresa3, empresa4};
    }

    @isTest
    public static void consultarFaturasPeloChatbotTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Conta__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        GerenciaFaturaVindiBotController.BotInputs input = new GerenciaFaturaVindiBotController.BotInputs();
        input.tipoOperacao = 'CONSULTAR';
        input.idConta = conta.Id;

        Test.startTest();
        List<GerenciaFaturaVindiBotController.BotOutputs> botOutputs = GerenciaFaturaVindiBotController.iniciar(new List<GerenciaFaturaVindiBotController.BotInputs>{input});
        Test.stopTest();

        System.assertEquals(6, botOutputs[0].faturas.size(), 'Deveria ter um total de 6 faturas');
        System.assertEquals('6061715', botOutputs[0].faturas[0].id, 'O id da primeira fatura deveria ser 6061715');
        System.assertEquals(2, botOutputs[0].faturasEmAberto.size(), 'Deveria ter duas faturas em aberto, sendo uma com status pendente e a outra com status processando');
    }

    @isTest
    public static void reemitirCobrancaPeloChatbotTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Conta__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        GerenciaFaturaVindiUseCase.FaturaDTO faturaEscolhida = new GerenciaFaturaVindiUseCase.FaturaDTO();
        faturaEscolhida.idCobrancaAberta = '6156432';
        faturaEscolhida.Status = 'Pendente';
        faturaEscolhida.pagamentoEmBoleto = false;

        GerenciaFaturaVindiBotController.BotInputs input = new GerenciaFaturaVindiBotController.BotInputs();
        input.tipoOperacao = 'BOLETO';
        input.idConta = conta.Id;
        input.faturaEscolhida = faturaEscolhida;

        Test.startTest();
        List<GerenciaFaturaVindiBotController.BotOutputs> botOutputs = GerenciaFaturaVindiBotController.iniciar(new List<GerenciaFaturaVindiBotController.BotInputs>{input});
        Test.stopTest();

        System.assertEquals('https://sandbox-app.vindi.com.br/customer/charges/6156435?b=5751777&m=6236&t=5098c7fe-0ec4-49cc-a226-b9c4e6ff9912', botOutputs[0].urlBoleto, 'Deveria ter essa url de boleto');
    }

    @isTest
    public static void enviarEmailParaCobrancaJaEmBoletoPeloChatbotTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contrato_Pai__c contratoPai = [SELECT Id, Name, Conta__c FROM Contrato_Pai__c];

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostReissueResource');
        mock.setStatusCode(200);
        Test.setMock(HttpCalloutMock.class, mock);

        GerenciaFaturaVindiUseCase.FaturaDTO faturaEscolhida = new GerenciaFaturaVindiUseCase.FaturaDTO();
        faturaEscolhida.idCobrancaAberta = '6156432';
        faturaEscolhida.Status = 'Pendente';
        faturaEscolhida.pagamentoEmBoleto = true;
        faturaEscolhida.urlBoleto = 'https://sandbox-app.vindi.com.br/customer/charges/6156435?b=5751777&m=6236&t=5098c7fe-0ec4-49cc-a226-b9c4e6ff9912';

        GerenciaFaturaVindiBotController.BotInputs input = new GerenciaFaturaVindiBotController.BotInputs();
        input.tipoOperacao = 'BOLETO';
        input.idConta = conta.Id;
        input.faturaEscolhida = faturaEscolhida;

        Test.startTest();
        List<GerenciaFaturaVindiBotController.BotOutputs> botOutputs = GerenciaFaturaVindiBotController.iniciar(new List<GerenciaFaturaVindiBotController.BotInputs>{input});
        Test.stopTest();

        System.assertEquals(faturaEscolhida.urlBoleto, botOutputs[0].urlBoleto, 'A url do boleto do output deveria ser a mesma url da fatura escolhida');
    }

    @isTest
    public static void enviarExtratoPorEmailTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        GerenciaFaturaVindiBotController.BotInputs input = new GerenciaFaturaVindiBotController.BotInputs();
        input.tipoOperacao = 'EXTRATO';
        input.idConta = conta.Id;

        Test.startTest();
        List<GerenciaFaturaVindiBotController.BotOutputs> botOutputs = GerenciaFaturaVindiBotController.iniciar(new List<GerenciaFaturaVindiBotController.BotInputs>{input});
        Test.stopTest();

        System.assertEquals(true, botOutputs[0].enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        List<GerenciaFaturaVindiBotController.BotOutputs> botOutputs = GerenciaFaturaVindiBotController.iniciar(new List<GerenciaFaturaVindiBotController.BotInputs>());

        System.assert(botOutputs.isEmpty());

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}