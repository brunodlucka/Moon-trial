@isTest
public class GerenciaTokenBotUseCaseTest {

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
        GerenciaTokenBotUseCase.Resultado resultado = new GerenciaTokenBotUseCase(TestUtils.obterPrimeiroContatoEncontrado()).gerar();

        System.assert(resultado.token != null, 'Deveria ter gerado um token aleatório');
        System.assert(resultado.horaCriacaoToken != null, 'Deveria ter preenchido a hora de criação do token');
    }

    @isTest
    public static void validarTokenValidoTest() {
        GerenciaTokenBotUseCase.Resultado resultado = new GerenciaTokenBotUseCase(TestUtils.obterPrimeiroContatoEncontrado(), 123456, 123456, Datetime.now()).validar();

        System.assert(resultado.isTokenValido == true, 'O token deveria ser válido');
    }

    @isTest
    public static void validarTokenInvalidoTest() {
        GerenciaTokenBotUseCase.Resultado resultado = new GerenciaTokenBotUseCase(TestUtils.obterPrimeiroContatoEncontrado(), 123456, 654321, Datetime.now()).validar();

        System.assert(resultado.isTokenValido == false, 'O token deveria ser inválido');
    }

    @isTest
    public static void validarTokenExpiradoTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        GerenciaTokenBotUseCase.Resultado resultado = new GerenciaTokenBotUseCase(contato, 123456, 123456, Datetime.now().addMinutes(-6)).validar();

        System.assert(resultado.isTokenExpirado == true, 'O token deveria estar expirado');
    }

    @isTest
    public static void erroAoEnviarEmailTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        contato.email = null;
        update contato;

        GerenciaTokenBotUseCase.Resultado resultado = new GerenciaTokenBotUseCase(contato).gerar();

        System.assert(resultado.token == null, 'O token deveria ser nulo');
        System.assert(resultado.horaCriacaoToken == null, 'A hora de criação do token deveria ser nula');
    }
}