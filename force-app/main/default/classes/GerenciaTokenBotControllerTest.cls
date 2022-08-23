@isTest
public class GerenciaTokenBotControllerTest {

    @TestSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Empresa__c valorParametrizado = new Empresa__c();
        valorParametrizado.Name = 'MinutosValidadeToken';
        valorParametrizado.Valor__c = '5';
        insert valorParametrizado;
    }

    @isTest
    public static void gerarTokenTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        GerenciaTokenBotController.BotInputs input = new GerenciaTokenBotController.BotInputs();
        input.tipoOperacao = 'GERAR';
        input.contato = contato;

        List<GerenciaTokenBotController.BotOutputs> outputs = GerenciaTokenBotController.iniciar(new List<GerenciaTokenBotController.BotInputs>{input});

        System.assert(outputs[0].token != null, 'Deveria ter gerado um token aleatório');
        System.assert(outputs[0].horaCriacaoToken != null, 'Deveria ter preenchido a hora de criação do token');
    }

    @isTest
    public static void validarTokenValidoTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        GerenciaTokenBotController.BotInputs input = new GerenciaTokenBotController.BotInputs();
        input.tipoOperacao = 'VALIDAR';
        input.contato = contato;
        input.tokenGerado = 123456;
        input.tokenDigitado = 123456;
        input.horaCriacaoToken = Datetime.now();

        List<GerenciaTokenBotController.BotOutputs> outputs = GerenciaTokenBotController.iniciar(new List<GerenciaTokenBotController.BotInputs>{input});
        System.assert(outputs[0].isTokenValido == true, 'O token deveria ser válido');
    }

    @isTest
    public static void validarTokenInvalidoTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        GerenciaTokenBotController.BotInputs input = new GerenciaTokenBotController.BotInputs();
        input.tipoOperacao = 'VALIDAR';
        input.contato = contato;
        input.tokenGerado = 123456;
        input.tokenDigitado = 654321;
        input.horaCriacaoToken = Datetime.now();

        List<GerenciaTokenBotController.BotOutputs> outputs = GerenciaTokenBotController.iniciar(new List<GerenciaTokenBotController.BotInputs>{input});
        System.assert(outputs[0].isTokenValido == false, 'O token deveria ser inválido');
    }

    @isTest
    public static void validarTokenExpiradoTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        GerenciaTokenBotController.BotInputs input = new GerenciaTokenBotController.BotInputs();
        input.tipoOperacao = 'VALIDAR';
        input.contato = contato;
        input.tokenGerado = 123456;
        input.tokenDigitado = 123456;
        input.horaCriacaoToken = Datetime.now().addMinutes(-6);

        List<GerenciaTokenBotController.BotOutputs> outputs = GerenciaTokenBotController.iniciar(new List<GerenciaTokenBotController.BotInputs>{input});
        System.assert(outputs[0].isTokenExpirado == true, 'O token deveria estar expirado');
    }

    @isTest
    public static void erroAoEnviarEmailTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        contato.email = null;
        update contato;

        GerenciaTokenBotController.BotInputs input = new GerenciaTokenBotController.BotInputs();
        input.tipoOperacao = 'GERAR';
        input.contato = contato;

        List<GerenciaTokenBotController.BotOutputs> outputs = GerenciaTokenBotController.iniciar(new List<GerenciaTokenBotController.BotInputs>{input});

        System.assert(outputs[0].token == null, 'O token deveria ser nulo');
        System.assert(outputs[0].horaCriacaoToken == null, 'A hora de criação do token deveria ser nula');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        GerenciaTokenBotController.BotInputs input = new GerenciaTokenBotController.BotInputs();
        List<GerenciaTokenBotController.BotOutputs> outputs = GerenciaTokenBotController.iniciar(new List<GerenciaTokenBotController.BotInputs>{input});

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}