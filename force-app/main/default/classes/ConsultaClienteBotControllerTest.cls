@isTest
public class ConsultaClienteBotControllerTest {

    @TestSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
    }

    @isTest
    public static void consultaContatoPrincipalTest() {
        List<String> cpfRecebido = new List<String>{'47275101033'};
        List<ConsultaClienteBotController.BotOutputs> botOutputs = ConsultaClienteBotController.iniciar(cpfRecebido);

        System.assertEquals(ConfiguracaoEmpresaUtils.PRINCIPAL_RT, botOutputs[0].contato.RecordTypeId, 'Deveria ter retornado o contato principal');
        System.assertEquals(cpfRecebido[0], botOutputs[0].contato.CPF__c, 'O CPF do Contato deveria ser 47275101033');
        System.assertEquals(botOutputs[0].conta.Id, botOutputs[0].contato.AccountId, 'O Contato deveria estar vinculado à Conta');
        System.assertEquals('email@test.com', botOutputs[0].contato.Email, 'O email do Contato deveria ser email@test.com');

        System.assertEquals(true, botOutputs[0].isTitular, 'Deveria ter retornado isTitular igual a verdadeiro');
        System.assertEquals(AccountPickListsValues.PROSPECT, botOutputs[0].tipoDaConta, 'Deveria ter retornado uma conta do tipo Prospect');
        System.assertEquals('ema**@test.com', botOutputs[0].emailMask, 'O email com a máscara deveria ser ema**@test.com');

        System.assertEquals(cpfRecebido[0], botOutputs[0].conta.Numero_do_Documento_1__c, 'O CPF da Conta deveria ser 47275101033');
        System.assertEquals('email@test.com', botOutputs[0].conta.Email__c, 'O email da Conta deveria ser email@test.com');
    }

    @isTest
    public static void consultaContatoDependenteTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        contato.Principal__c = false;
        contato.RecordTypeId = ConfiguracaoEmpresaUtils.DEPENDENTE_RT;
        contato.CPF__c = '16781674790';
        update contato;

        List<String> cpfRecebido = new List<String>{'16781674790'};
        List<ConsultaClienteBotController.BotOutputs> botOutputs = ConsultaClienteBotController.iniciar(cpfRecebido);

        System.assertEquals(ConfiguracaoEmpresaUtils.DEPENDENTE_RT, botOutputs[0].contato.RecordTypeId, 'Deveria ter retornado o contato dependente');
        System.assertEquals(cpfRecebido[0], botOutputs[0].contato.CPF__c, 'O CPF do Contato deveria ser 16781674790');
        System.assertEquals(botOutputs[0].conta.Id, botOutputs[0].contato.AccountId, 'O Contato deveria estar vinculado à Conta');
        System.assertEquals('email@test.com', botOutputs[0].contato.Email, 'O email do Contato deveria ser email@test.com');

        System.assertEquals(false, botOutputs[0].isTitular, 'Deveria ter retornado isTitular igual a falso');
        System.assertEquals(AccountPickListsValues.PROSPECT, botOutputs[0].tipoDaConta, 'Deveria ter retornado uma conta do tipo Prospect');
        System.assertEquals('ema**@test.com', botOutputs[0].emailMask, 'O email com a máscara deveria ser ema**@test.com');

        System.assertEquals('47275101033', botOutputs[0].conta.Numero_do_Documento_1__c, 'O CPF da Conta deveria ser 47275101033');
        System.assert(cpfRecebido[0] != botOutputs[0].conta.Numero_do_Documento_1__c, 'O CPF do Contato dependente deveria ser diferente do CPF da Conta');
        System.assertEquals('email@test.com', botOutputs[0].conta.Email__c, 'O email da Conta deveria ser email@test.com');
    }

    @isTest
    public static void consultaClienteInexistenteTest() {
        List<ConsultaClienteBotController.BotOutputs> botOutputs = ConsultaClienteBotController.iniciar(new List<String>{'79246248139'});

        System.assert(botOutputs[0].contato == null, 'O Contato deveria ser nulo pois o CPF não existe na base');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        List<ConsultaClienteBotController.BotOutputs> botOutputs = ConsultaClienteBotController.iniciar(new List<String>());

        System.assert(botOutputs.isEmpty());

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}