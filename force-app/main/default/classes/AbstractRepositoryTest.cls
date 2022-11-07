@isTest
public class AbstractRepositoryTest {
    
     @isTest
    static void metodoCadastrarList_Test() {
        Account conta = TestUtils.criarConta(false);
        
        Test.startTest();
        AccountRepository contaRepo = new AccountRepository();
        contaRepo.cadastrar(new List<SObject>{conta});
        Test.stopTest();
        
        List<Account> contas = [SELECT ID FROM Account];
        System.AssertEquals(1, contas.size());
    }
    
	
    @isTest
    static void metodoCadastrar_Test() {
        Account conta = TestUtils.criarConta(false);
        
        Test.startTest();
        AccountRepository contaRepo = new AccountRepository();
        contaRepo.cadastrar(conta);
        Test.stopTest();
        
        List<Account> contas = [SELECT ID FROM Account];
        System.AssertEquals(1, contas.size());
    }
    
    @isTest
    static void metodoAtualizar_Test() {
        Account conta = TestUtils.criarConta(true);
        
        Test.startTest();
        AccountRepository contaRepo = new AccountRepository();
        conta.Name = 'Bruno';
        contaRepo.atualizar(conta);
        Test.stopTest();
        
        List<Account> contas = [SELECT ID FROM Account];
        System.AssertEquals(1, contas.size());
    }
     
    @isTest
    static void metodoAtualizarList_Test() {
        Account conta = TestUtils.criarConta(true);
        
        Test.startTest();
        AccountRepository contaRepo = new AccountRepository();
        contaRepo.atualizar(new List<SObject>{conta});
        Test.stopTest();
        
        List<Account> contas = [SELECT ID FROM Account];
        System.AssertEquals(1, contas.size());
    }
 
    @isTest
    static void metodoAtualizarAllOrNone_Test() {
		List<Account> contas = new List<Account>();
        Account conta = TestUtils.criarConta(true);
        Account conta2 = TestUtils.criarConta(false);
        		conta2.Email__c = 'teste@teste.com.br';
        		conta2.Numero_do_Documento_1__c = '16433895301';
        insert conta2;
        
        conta.Name = 'Update1';
        conta2.Name = 'Update2';
        contas.add(conta);
        contas.add(conta2);
        
        Test.startTest();
        List<Database.SaveResult> sr = new AccountRepository().atualizar(contas, false);
        Test.stopTest();
            
        System.assert(sr.size() > 0);
    }
    
    @isTest
    static void metodoCadastrarAtualiazr_Test() {
        Account conta = TestUtils.criarConta(true);
        
        Test.startTest();
        AccountRepository contaRepo = new AccountRepository();
        contaRepo.cadastrarAtualizar(new List<SObject>{conta});
        Test.stopTest();
        
        List<Account> contas = [SELECT ID FROM Account];
        System.AssertEquals(1, contas.size());
    }
    
    @isTest
    static void metodoExcluirList_Test() {
        Account conta = TestUtils.criarConta(true);
        
        Test.startTest();
        AccountRepository contaRepo = new AccountRepository();
        contaRepo.excluir(new List<SObject>{conta});
        Test.stopTest();
        
        List<Account> contas = [SELECT ID FROM Account];
        System.AssertEquals(0, contas.size());
    }
    
     @isTest
    static void metodoExcluir_Test() {
        Account conta = TestUtils.criarConta(true);
        
        Test.startTest();
        AccountRepository contaRepo = new AccountRepository();
        contaRepo.excluir(conta);
        Test.stopTest();
        
        List<Account> contas = [SELECT ID FROM Account];
        System.AssertEquals(0, contas.size());
    }

    @isTest
    public static void logarErros_Test() {
        List<Administracao_Hotelaria__c> hoteis = new List<Administracao_Hotelaria__c>();
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();

        /*forçando erro criando registro sem dependências obrigatórias */
        hotel.CEP_hotel_Omnibees__c = '88888888';

        hoteis.add(hotel);
        
        Test.startTest();
        AdministracaoHotelariaRepository repo = new AdministracaoHotelariaRepository();
        /*Este método chamará o logarErros da AbstractRepository */
        repo.inserirOuAtualizarPorCodigoDoHotel(hoteis);
        Test.stopTest();
    }
}