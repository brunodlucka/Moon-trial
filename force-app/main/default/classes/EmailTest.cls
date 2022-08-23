@isTest
public class EmailTest {

    @isTest 
    public static void enviarEmailTest() {

        Account conta = TestUtils.criarConta(true);
        String assunto = 'Teste Email';
        String corpo = 'Teste Email';
        String[] destinatarios = new String[] {conta.Email__c, 'teste@teste.com'};
        String remetente = 'teste2@teste.com';

        Email emailClass = new Email(assunto, corpo, destinatarios, remetente, conta.Id);
        emailClass.enviar();
    }

    @isTest 
    public static void parametrosInvalidosDeveGerarLogExcecaoTest() {

        Account conta = TestUtils.criarConta(true);
        String assunto = '';
        String corpo = '';
        String[] destinatarios = new String[] {conta.Name, ''};
        String remetente = '';

        Email emailClass = new Email(assunto, corpo, destinatarios, remetente, conta.Name);
        emailClass.enviar();

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}