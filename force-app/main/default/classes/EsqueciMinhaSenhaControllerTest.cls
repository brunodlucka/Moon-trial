@isTest
public class EsqueciMinhaSenhaControllerTest {

    @TestSetup
    public static void criarDados(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
    }

    @isTest
    public static void cpfValidoTest() {
        User usuarioPortal = TestUtils.criarUsuarioPortal (
            TestUtils.obterPrimeiraContaEncontrada(), 
            TestUtils.obterPrimeiroContatoEncontrado(), 
            false
        );
        usuarioPortal.CPF__c = '22265356670';
        insert usuarioPortal;

        Boolean sucesso = EsqueciMinhaSenhaController.executar('22265356670');

        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(!sucesso, 'Não deveria ter retornado sucesso pois Site.forgotPassword() nunca retorna true em classes de teste');
        System.assert(logs.isEmpty(), 'Não deveria ter gerado log de exceção');
    }

    @isTest
    public static void cpfNaoEncontradoNaoDeveRetornarSucessoTest() {
        Boolean sucesso = EsqueciMinhaSenhaController.executar('22265356670');

        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(!sucesso, 'Não deveria ter retornado sucesso, pois não existe usuário com este CPF');
        System.assert(logs.isEmpty(), 'Não deveria ter gerado log de exceção');
    }

    @isTest
    public static void usuarioInativoNaoDeveRetornarSucessoTest() {
        User usuarioPortal = TestUtils.criarUsuarioPortal (
            TestUtils.obterPrimeiraContaEncontrada(), 
            TestUtils.obterPrimeiroContatoEncontrado(), 
            false
        );
        usuarioPortal.CPF__c = '22265356670';
        insert usuarioPortal;

        usuarioPortal = [SELECT Id, IsActive FROM User WHERE CPF__c = '22265356670' LIMIT 1];
        usuarioPortal.IsActive = false;
        update usuarioPortal;

        Boolean sucesso = EsqueciMinhaSenhaController.executar('22265356670');

        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(!sucesso, 'Não deveria ter retornado sucesso, pois o usuário não está ativo');
        System.assert(logs.isEmpty(), 'Não deveria ter gerado log de exceção');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        Boolean sucesso = EsqueciMinhaSenhaController.executar(null);

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(!sucesso, 'Não deveria ter retornado sucesso, pois ocorreu uma exceção');
        System.assertNotEquals(null, log, 'Deveria ter gerado log de exceção');
    }

    @isTest
    public static void testTest() {
        User usuarioPortal = TestUtils.criarUsuarioPortal (
            TestUtils.obterPrimeiraContaEncontrada(), 
            TestUtils.obterPrimeiroContatoEncontrado(), 
            false
        );
        usuarioPortal.CPF__c = '22265356670';
        insert usuarioPortal;

        System.debug('Site.forgotPassword >>>> ' + Site.forgotPassword('newUser@yahoo.com'));
    }

<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
