@isTest
public class ContactRepositoryTest {
    public static final String PRIMEIRO_NOME = 'Eliosvaldo del Muente';
    public static final String NOME_CONTA2 = 'Teste Conta sem Contato';
    public static final String CPF_CONTA2 = '13211480706';
    public static final String EMAIL_CONTA2 = 'testeda@contasemcontato.com';
    private static final String ID_INEXISTENTE = '0010500000MgRA7AAN';

    @TestSetup 
    static void criarDados(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, false);
        contato.Principal__c = true;
        contato.FirstName = PRIMEIRO_NOME;
        contato.CPF__c = CPF_CONTA2;
        insert contato;

        Account conta2 = TestUtils.criarConta(false);
        conta2.Name = NOME_CONTA2;
        conta2.Numero_do_Documento_1__c = CPF_CONTA2;
        conta2.Email__c = EMAIL_CONTA2;
        insert conta2;
    }

    @isTest 
    static void obterContatoPrincipalDaConta(){
        Account conta = [SELECT ID, Name FROM Account WHERE Name != 'Teste Conta sem Contato' LIMIT 1];

        test.startTest();
        Contact contato = new ContactRepository().obterContatoPrincipalDa(conta);
        test.stopTest();

        System.assert(contato != null);
    }

    @isTest 
    static void obterContatoPrincipalDaConta_Fail(){
        Account conta = [SELECT ID, Name FROM Account WHERE Name = 'Teste Conta sem Contato' LIMIT 1];

        test.startTest();
        Contact contato = new ContactRepository().obterContatoPrincipalDa(conta);
        test.stopTest();

        System.assertEquals(null, contato);
    }
    
    @isTest 
    static void obterContatoPrincipalDaContaComId(){
        Account conta = [SELECT ID, Name FROM Account WHERE Name != 'Teste Conta sem Contato' LIMIT 1];

        test.startTest();
        Contact contato = new ContactRepository().obterContatoPrincipalDa(conta.Id);
        test.stopTest();

        System.assert(contato != null);
    }

    @isTest 
    static void obterContatoPrincipalDaContaComId_Fail(){
        Account conta = [SELECT ID, Name FROM Account WHERE Name = 'Teste Conta sem Contato' LIMIT 1];

        test.startTest();
        Contact contato = new ContactRepository().obterContatoPrincipalDa(conta.Id);
        test.stopTest();

        System.assertEquals(null, contato);
    }

    @isTest 
    static void obterPorCPF_Test(){

        test.startTest();
        Contact contato = new ContactRepository().obterPor('13211480706');
        test.stopTest();

        System.assert(contato != null);
    }
    
    @isTest 
    static void obterPorCPF_Fail(){

        test.startTest();
        Contact contato = new ContactRepository().obterPor('00000000000');
        test.stopTest();

        System.assert(contato == null);
    }

    @isTest
    static void obterPorIds_Test(){
        List<Contact> listaContatos = [SELECT id FROM Contact];
        List<String> listaIds = new List<String>();

        for(Contact contato: listaContatos) {
            listaIds.add(contato.Id);
        }
        
        test.startTest();
        List<Contact> contatos = new ContactRepository().obterPorIds(listaIds);
        test.stopTest();

        System.assert(contatos != null);
    }

    @isTest
    static void obterPorIds_Fail(){
        List<Contact> listaContatos = [SELECT id FROM Contact];
        List<String> listaIds = new List<String>();
        listaIds.add(ID_INEXISTENTE);
        
        test.startTest();
        List<Contact> contatos = new ContactRepository().obterPorIds(listaIds);
        test.stopTest();

        System.assert(contatos == null);
    }
}