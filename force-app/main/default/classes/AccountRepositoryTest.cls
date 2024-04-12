@isTest
public class AccountRepositoryTest {
    private static final String ID_INEXISTENTE = '0010500000MgRA7AAN';
    private static final String ID_VINDI = '7';
    private static final String CPF_NAO_CADASTRADO = '01253343896';
    private static final String EMAIL_NAO_CADASTRADO = 'messi@psg.com';
    private static final String ID_VINDI_NAO_CADASTRADO = '30';
    private static final String ID_ASSINATURA_VINDI = '1';

    @TestSetup 
    static void criarDados() {
        Account conta = TestUtils.criarConta(false);
        conta.Id_Vindi__c = ID_VINDI;
        conta.Id_Assinatura_Vindi__c = ID_ASSINATURA_VINDI;
        insert conta;
    }

    @isTest 
    static void obterPorId() {
        List<Account> listaContas = [SELECT Id FROM Account];

        Test.startTest();
        Account conta = new AccountRepository().obterPorId(listaContas[0].Id);
        Test.stopTest();

        System.assert(conta !=null);
    }

    @isTest 
    static void obterPorId_Fail() {
        Test.startTest();
        Account conta= new AccountRepository().obterPorId(ID_INEXISTENTE);
        Test.stopTest();

        System.assertEquals(null, conta);
    }
    
    @isTest 
    static void obterPorIds() {
        List<Account> listaContas = [SELECT Id FROM Account];
        List<String> listaIds = new List<String>();
        
        for(Account conta : listaContas) {
            listaIds.add(conta.Id);
        }

        Test.startTest();
        List<Account> contas = new AccountRepository().obterPorIds(listaIds);
        Test.stopTest();

        System.assert(contas !=null);
    }

     @isTest 
    static void obterPorIds_Fail() {
        List<Account> listaContas = [SELECT Id FROM Account];
        List<String> listaIds = new List<String>();
        listaIds.add(ID_INEXISTENTE);

        Test.startTest();
        List<Account> contas = new AccountRepository().obterPorIds(listaIds);
        Test.stopTest();

        System.assert(contas ==null);
    }
    
    @isTest 
    static void obterPorCpf() {
        Account contaCPF = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
        Account conta = new AccountRepository().obterPeloCPF(contaCPF.Numero_do_Documento_1__c);
        Test.stopTest();

        System.assert(conta != null);
    }

    @isTest 
    static void obterPorCpf_Fail() {
        Test.startTest();
        Account conta = new AccountRepository().obterPeloCPF(CPF_NAO_CADASTRADO);
        Test.stopTest();

        System.assertEquals(null, conta);
    }

    @isTest 
    static void obterPeloEmail() {
        Account contaEmail = TestUtils.obterPrimeiraContaEncontrada();
        Test.startTest();
        Account conta = new AccountRepository().obterPeloEmail(contaEmail.Email__c);
        Test.stopTest();

        System.assert(conta != null);
    }

    @isTest 
    static void obterPeloEmail_Fail() {
        Test.startTest();
        Account conta = new AccountRepository().obterPeloEmail(EMAIL_NAO_CADASTRADO);
        Test.stopTest();

        System.assertEquals(null, conta);
    }

    @isTest 
    static void obterPorIdVindi() {
        Account contaId = TestUtils.obterPrimeiraContaEncontrada();
        Test.startTest();
        Account conta = new AccountRepository().obterPorIdVindi(contaId.Id_Vindi__c);
        Test.stopTest();

        System.assert(conta != null);
    }

    @isTest static void obterPorIdVindi_Fail() {

        Test.startTest();
        Account conta = new AccountRepository().obterPorIdVindi(ID_VINDI_NAO_CADASTRADO);
        Test.stopTest();

        System.assertEquals(null, conta);
    }

    @isTest
    public static void deveBuscarContaPeloIdAssinaturaVindiTest() {
        Test.startTest();
        Account conta = new AccountRepository().obterPeloIdAssinaturaVindi(ID_ASSINATURA_VINDI);
        Account contaNaoEncontrada = new AccountRepository().obterPeloIdAssinaturaVindi('invalid');
        Test.stopTest();

        Assert.isNotNull(conta);
        Assert.isNull(contaNaoEncontrada);
    }
}