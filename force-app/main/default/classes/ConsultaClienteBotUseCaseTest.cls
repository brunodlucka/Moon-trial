@isTest
public class ConsultaClienteBotUseCaseTest {

    @TestSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
    }

    @isTest
    public static void consultaContatoPrincipalTest() {
        String cpfRecebido = '47275101033';
        ConsultaClienteBotUseCase.Resultado resultado = new ConsultaClienteBotUseCase(cpfRecebido).consultar();

        System.assertEquals(ConfiguracaoEmpresaUtils.PRINCIPAL_RT, resultado.contato.RecordTypeId, 'Deveria ter retornado o contato principal');
        System.assertEquals(cpfRecebido, resultado.contato.CPF__c, 'O CPF do Contato deveria ser 47275101033');
        System.assertEquals(resultado.conta.Id, resultado.contato.AccountId, 'O Contato deveria estar vinculado à Conta');
        System.assertEquals('email@test.com', resultado.contato.Email, 'O email do Contato deveria ser email@test.com');

        System.assertEquals(true, resultado.isTitular, 'Deveria ter retornado isTitular igual a verdadeiro');
        System.assertEquals(AccountPickListsValues.PROSPECT, resultado.tipoDaConta, 'Deveria ter retornado uma conta do tipo Prospect');
        System.assertEquals('ema**@test.com', resultado.emailMask, 'O email com a máscara deveria ser ema**@test.com');

        System.assertEquals(cpfRecebido, resultado.conta.Numero_do_Documento_1__c, 'O CPF da Conta deveria ser 47275101033');
        System.assertEquals('email@test.com', resultado.conta.Email__c, 'O email da Conta deveria ser email@test.com');
    }

    @isTest
    public static void consultaContatoDependenteTest() {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        contato.Principal__c = false;
        contato.RecordTypeId = ConfiguracaoEmpresaUtils.DEPENDENTE_RT;
        contato.CPF__c = '16781674790';
        update contato;

        String cpfRecebido = '16781674790';
        ConsultaClienteBotUseCase.Resultado resultado = new ConsultaClienteBotUseCase(cpfRecebido).consultar();

        System.assertEquals(ConfiguracaoEmpresaUtils.DEPENDENTE_RT, resultado.contato.RecordTypeId, 'Deveria ter retornado o contato dependente');
        System.assertEquals(cpfRecebido, resultado.contato.CPF__c, 'O CPF do Contato deveria ser 16781674790');
        System.assertEquals(resultado.conta.Id, resultado.contato.AccountId, 'O Contato deveria estar vinculado à Conta');
        System.assertEquals('email@test.com', resultado.contato.Email, 'O email do Contato deveria ser email@test.com');

        System.assertEquals(false,resultado.isTitular, 'Deveria ter retornado isTitular igual a falso');
        System.assertEquals(AccountPickListsValues.PROSPECT, resultado.tipoDaConta, 'Deveria ter retornado uma conta do tipo Prospect');
        System.assertEquals('email@test.com', resultado.contato.Email, 'O email do Contato deveria ser email@test.com');

        System.assertEquals('47275101033', resultado.conta.Numero_do_Documento_1__c, 'O CPF da Conta deveria ser 47275101033');
        System.assert(cpfRecebido != resultado.conta.Numero_do_Documento_1__c, 'O CPF do Contato dependente deveria ser diferente do CPF da Conta');
        System.assertEquals('email@test.com', resultado.conta.Email__c, 'O email da Conta deveria ser email@test.com');
    }

    @isTest
    public static void consultaClienteInexistenteTest() {
        ConsultaClienteBotUseCase.Resultado resultado = new ConsultaClienteBotUseCase('79246248139').consultar();

        System.assert(resultado.contato == null, 'O Contato deveria ser nulo pois o CPF não existe na base');
    }
}