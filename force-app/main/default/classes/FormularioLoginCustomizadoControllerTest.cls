@isTest
public class FormularioLoginCustomizadoControllerTest {

    @TestSetup
    public static void criarDados(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
    }

    @isTest
    public static void deveEfetuarLoginComSucessoTest() {
        User usuarioPortal = TestUtils.criarUsuarioPortal (
            TestUtils.obterPrimeiraContaEncontrada(), 
            TestUtils.obterPrimeiroContatoEncontrado(), 
            false
        );
        usuarioPortal.CPF__c = '22265356670';
        insert usuarioPortal;

        Test.startTest();
        FormularioLoginCustomizadoController.Resposta resposta = FormularioLoginCustomizadoController.login (
            '22265356670', 
            '1234', 
            '/comunidade'
        );
        Test.stopTest();

        System.assert(resposta.logouComSucesso, 'Deveria ter logado com sucesso');
        System.assert(resposta instanceof FormularioLoginCustomizadoController.Sucesso, 'Deveria ser uma instancia da classe interna Sucesso');
        System.assertEquals(null, resposta.url, 'A url deveria ser nula pois Site.login() sempre retorna nulo em classes de teste');
    }

    @isTest
    public static void cpfNaoEncontradoDeveRetornarFalhaTest() {
        Test.startTest();
        FormularioLoginCustomizadoController.Resposta resposta = FormularioLoginCustomizadoController.login (
            '22265356670', 
            '1234', 
            '/comunidade'
        );
        Test.stopTest();

        System.assert(!resposta.logouComSucesso, 'NÃO deveria ter logado com sucesso');
        System.assert(resposta instanceof FormularioLoginCustomizadoController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(null, resposta.url, 'A url deveria ser nula pois Site.login() sempre retorna nulo em classes de teste');
    }

    @isTest
    public static void usuarioInativoDeveRetornarFalhaTest() {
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

        Test.startTest();
        FormularioLoginCustomizadoController.Resposta resposta = FormularioLoginCustomizadoController.login (
            '22265356670', 
            '1234', 
            '/comunidade'
        );
        Test.stopTest();

        System.assert(!resposta.logouComSucesso, 'NÃO deveria ter logado com sucesso');
        System.assert(resposta instanceof FormularioLoginCustomizadoController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(null, resposta.url, 'A url deveria ser nula pois Site.login() sempre retorna nulo em classes de teste');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        Test.startTest();
        FormularioLoginCustomizadoController.Resposta resposta = FormularioLoginCustomizadoController.login (
            null, 
            '1234', 
            '/comunidade'
        );
        Test.stopTest();

        System.assert(!resposta.logouComSucesso, 'NÃO deveria ter logado com sucesso');
        System.assert(resposta instanceof FormularioLoginCustomizadoController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(null, resposta.url, 'A url deveria ser nula pois Site.login() sempre retorna nulo em classes de teste');

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}
