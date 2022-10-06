@isTest
public class FiltroHotelControllerTest {
    public static final String ID_VINDI_FICTICIO = '172758';
       public static final Integer RENEW_QUANTITY_7 = 7;
    @testSetup 
    public static void setup(){
        User UserWithRole = [SELECT id, Name, UserRole.Name FROM User WHERE UserRole.PortalType = 'None' AND Profile.Name = 'Administrador do Sistema' AND isActive = true LIMIT 1];
        User u;
        Account acc;
        System.runAs(UserWithRole){
            acc = TestUtils.criarConta(true);
            acc.Numero_do_Documento_1__c = '39137050826';
            update acc;
            Contact c = TestUtils.criarContato(acc, true);
            
            u = new User(
                FirstName = 'TestFN2',
                LastName = 'TestLN2',
                Email = 'testsf2@invalid.com',
                ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
                Username = 'testsf2vjkf2@invalidtest.com',
                Title = 'TestTitle',
                Alias = 'TeA2',
                TimeZoneSidKey = 'America/Sao_Paulo',
                LanguageLocaleKey = 'pt_BR',
                LocaleSidKey = 'pt_BR',
                EmailEncodingKey = 'UTF-8',
                ContactId = c.Id,
                isActive = true
            );
            insert u;
        
        System.runAs(u){
            Contrato_Pai__c con = TestUtils.criarContratoPai(acc, false);
            con.Forma_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
            insert con;
        }
            
		Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(acc, true);
        Id bookPadraoId = Test.getStandardPricebookId();
        Contract contratoFilho = TestUtils.criarContratoFilho(false, acc, contratoPai, bookPadraoId);
        contratoFilho.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        insert contratoFilho;

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        produto.IdVindi__c = ID_VINDI_FICTICIO;
        produto.Valor_Maximo__c = 500;
        insert produto;

        PricebookEntry pricebookEntry = TestUtils.criarPricebookEntry(bookPadraoId, produto, 200);
        insert pricebookEntry;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, acc, produto, contratoFilho);
        assinaturaAtual.SBQQ__RenewalQuantity__c = RENEW_QUANTITY_7;
        insert assinaturaAtual;

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);
        }
        
    }
    
    @isTest 
    static void sucessoObterAssinaturaAtivaDoCasoDeReservaTest(){   
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        System.debug('ACC ' + acc);
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        System.debug('caso ' + caso);
        
        List<SBQQ__Subscription__c> assinaturasAtivasEncontradas = new List<SBQQ__Subscription__c>();
        
        Test.startTest();
        assinaturasAtivasEncontradas = FiltroHotelController.obterAssinaturasAtivas(caso.id);
        System.debug(assinaturasAtivasEncontradas);
        Test.stopTest();
		
        System.assertEquals('Ativo', assinaturasAtivasEncontradas[0].Status__c);
        System.assertEquals('Completo Duplo', assinaturasAtivasEncontradas[0].SBQQ__ProductName__c);       
    }
    
    @isTest 
   	static void sucessoObterAssinaturaAtivaDoUsuarioLogadoTest(){
        
        User u = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        System.debug('User ' + u);
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        System.debug('ACC ' + acc);
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        System.debug('caso ' + caso);
        
        List<SBQQ__Subscription__c> assinaturasAtivasEncontradas = new List<SBQQ__Subscription__c>();
        
        Test.startTest();
        System.runAs(u){
            Contrato_Pai__c con = TestUtils.obterPrimeiroContratoPaiEncontrado();
            con.Data_Ultima_Alteracao_Forma_Pagamento__c = Date.today();
            update con;
            
            assinaturasAtivasEncontradas = FiltroHotelController.obterAssinaturasAtivas(caso.id);
        }
        System.debug(assinaturasAtivasEncontradas);
        Test.stopTest();
        
        System.assertEquals('Ativo', assinaturasAtivasEncontradas[0].Status__c);
        System.assertEquals('Completo Duplo', assinaturasAtivasEncontradas[0].SBQQ__ProductName__c);       
    }
    
    @isTest
   	static void sucessoObterProdutosTest(){
		User u = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        System.runAs(u){
            List<Product2> produtos = FiltroHotelController.obterProdutosMontreal();
            System.assert(!produtos.isEmpty(), 'Deveria ter retornado produtos');
        }
    }
}