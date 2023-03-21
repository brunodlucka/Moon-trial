@isTest
public class AlterarSenhaControllerTest {

    @TestSetup
    public static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
    }

    @isTest
    public static void testAlteracaoDeSenhaComSucesso() {
        User usuarioPortal = TestUtils.criarUsuarioPortal (
            TestUtils.obterPrimeiraContaEncontrada(), 
            TestUtils.obterPrimeiroContatoEncontrado(), 
            true
        );

        System.setPassword(usuarioPortal.Id, 'Montreal1');

        Test.startTest();
        System.runAs(usuarioPortal) {
            String retorno = AlterarSenhaController.executar('Montreal1', 'Montreal2', 'Montreal2');
            System.assertEquals('OK', retorno);
        }
        Test.stopTest();
    }

    @isTest
    public static void testAlteracaoDeSenhaComErro() {
        User usuarioPortal = TestUtils.criarUsuarioPortal (
            TestUtils.obterPrimeiraContaEncontrada(), 
            TestUtils.obterPrimeiroContatoEncontrado(), 
            true
        );

        System.setPassword(usuarioPortal.Id, 'Montreal1');

        Test.startTest();
        System.runAs(usuarioPortal) {
            String retorno = AlterarSenhaController.executar(null, null, null);
            System.assertNotEquals('OK', retorno);
        }
        Test.stopTest();
    }
}