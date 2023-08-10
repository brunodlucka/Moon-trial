@isTest
public with sharing class QuoteRepositoryTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final String ID_INEXISTENTE = '00605000005kbx2AAA';

    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(false);
        conta.Type = 'Cliente';
        insert conta;

        Opportunity op = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, false);
        op.Tipo_da_Oportunidade__c = 'Adesão';
        insert op;

        SBQQ__Quote__c quotacao = TestUtils.criarCotacao(op, FORMA_DE_PAGAMENTO, true);
    }

    @isTest
    static void obterPorIdQuote() {
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();

        Test.startTest();
        SBQQ__Quote__c quoteEncontrada = new QuoteRepository().obterPorId(quote.Id);
        Test.stopTest();

        System.assert(quoteEncontrada != null);
    }

    @isTest
    static void obterPorIdsQuote() {
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();

        Test.startTest();
        List<SBQQ__Quote__c> quotes = new QuoteRepository().obterPorIds(new Set<Id>{quote.Id});
        Test.stopTest();

        System.assert(!quotes.isEmpty());
    }

    @isTest
    static void obterPorIdQuote_FAIL() {
        Test.startTest();
        SBQQ__Quote__c quote = new QuoteRepository().obterPorId(ID_INEXISTENTE);
        test.stopTest();

        System.assert(quote == null);
    }
    
    @isTest
    static void obterPorIdConta() { 
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        
        Test.startTest();
        SBQQ__Quote__c quote = new QuoteRepository().obterPor(conta.Id);
        Test.StopTest();
        
        System.assert(quote != null);
    }
    
    @isTest
    static void obterPorIdConta_FAIL() { 
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        
        Test.startTest();
        SBQQ__Quote__c quote = new QuoteRepository().obterPor(ID_INEXISTENTE);
        Test.StopTest();
        
        System.assert(quote == null);
    }
    
    @isTest
    static void obterPorIdOportunidade() {
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        
        Test.startTest();
        SBQQ__Quote__c quote = new QuoteRepository().obterPorIdOportunidade(op.Id);
        Test.StopTest();
        
        System.assert(quote != null);
    }
    
     @isTest
    static void obterCotacaoDeAdesaoMaisRecenteDaConta_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        quote.SBQQ__Type__c = QuotePickListsValues.ADESAO;
        update quote;
        
        Test.startTest();
        quote = new QuoteRepository().obterCotacaoDeAdesaoMaisRecenteDa(conta.Id);
        Test.StopTest();
        
        System.assert(quote != null);
    }    

    @isTest
    static void obterCotacoesSemClienteSapTest() {
        
        Test.startTest();
        List<SBQQ__Quote__c> quotes = new QuoteRepository().obterCotacoesSemClienteSap();
        Test.StopTest();
        
        Assert.isFalse(quotes.isEmpty());
    }    
}