@isTest public class QueryParametrizadaControllerTest {
    @testSetup static void setup(){
        User UserWithRole = [SELECT id, Name, UserRole.Name FROM User WHERE UserRole.PortalType = 'None' AND Profile.Name = 'Administrador do Sistema' AND isActive = true LIMIT 1];
        User u;
        
        System.runAs(UserWithRole){
            Account acc = TestUtils.criarConta(false);
            acc.Limite_de_Credito__c = 300;
            insert acc;
            
            Product2 produto = TestUtils.criarProdutoBasicoDuplo();
            insert produto;
            
            Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
            insert pricebook;
            
            SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.CARTAO_CREDITO, false);
            quote.SBQQ__Type__c = 'Renewal';
            insert quote;
            
            PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
            insert entradaTabelaPreco2;
    
            SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
            linha.IdVindiItemAssinatura__c = '799523';
            insert linha;
    
            Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(acc, true);
            Contract contratoFilho = TestUtils.criarContratoFilho(true, acc, contratoPai, pricebook.Id, quote.Id);
            
            SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, acc, produto, contratoFilho, linha);

            SBQQ__Subscription__c assinaturaProrrogada = TestUtils.criarAssinatura(true, acc, produto, contratoFilho);

            linha.SBQQ__RenewedSubscription__c = assinaturaProrrogada.Id;
            update linha;
            
            Asset asset = TestUtils.criarAtivo(false, acc, produto, assinatura);
            asset.Data_Validade_Fim__c = Date.today();
            insert asset;
            
            Contact c = TestUtils.criarContato(acc, true);
            
            u = new User(
                FirstName = 'TestFN',
                LastName = 'TestLN',
                Email = 'testsf@invalid.com',
                ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
                Username = 'testsf@invalid.com',
                Title = 'TestTitle',
                Alias = 'TestA',
                TimeZoneSidKey = 'America/Sao_Paulo',
                LanguageLocaleKey = 'pt_BR',
                LocaleSidKey = 'pt_BR',
                EmailEncodingKey = 'UTF-8',
                ContactId = c.Id,
                isActive = true
            );
            insert u;
        }
        
        Account acc2 = TestUtils.criarConta(false);
        acc2.Numero_do_Documento_1__c = '73936742545';
        acc2.Email__c = 'email2@test.com';
        acc2.Name = 'Test Account2';
        acc2.Limite_de_Credito__c = 450;
        insert acc2;
    }
    
    @isTest 
    static void getCountTest(){
        Test.startTest();
        Integer result = QueryParametrizadaController.getCount('SELECT count() FROM Account');
        Test.stopTest();
        System.assertEquals(2, result);
    }
    
    @isTest 
    static void getSumTest(){
        List<Account> accs = [SELECT Limite_de_Credito__c FROM Account];
        Test.startTest();
        Decimal result = QueryParametrizadaController.getSum('SELECT SUM(Limite_de_Credito__c) FROM Account');
        Test.stopTest();
        Decimal expected = accs[0].Limite_de_Credito__c + accs[1].Limite_de_Credito__c;
        System.assertEquals(expected, result);
    }
    
    @isTest 
    static void getAccountidCommunityTest(){
        User usuario = [SELECT id, Username FROM User WHERE Username = 'testsf@invalid.com'];
        string accountId;
        Test.startTest();
        System.runAs(usuario){
            accountId = QueryParametrizadaController.getAccountidCommunity();
        }
        Test.stopTest();
        System.assert(accountId != null);
    }
    
    @isTest 
    static void getDateTest(){
        Test.startTest();
        Date data = QueryParametrizadaController.getDate('SELECT Data_Validade_Fim__c FROM Asset');
        Test.stopTest();
        System.assert(data != null);
    }
    
    @isTest 
    static void getSubscriptionsTest(){
        Test.startTest();
        List<SBQQ__Subscription__c> subs = QueryParametrizadaController.getSubscriptions();
        Test.stopTest();
        System.assert(subs != null);
    }

    @isTest
    static void deveObterFonteDeDadosDaTabelaDeAssinaturasComSucessoTest() {
        Test.startTest();
        List<SBQQ__Subscription__c> subs = QueryParametrizadaController.obterFonteDeDadosDaTabelaDeAssinaturasLWC();
        Test.stopTest();
        System.assert(subs != null);
    }
}