/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 04-02-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public class QuoteLineRepositoryTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;
    public static final Decimal PRECO = 30.0;
    public static final String ID_INEXISTENTE = 'a1c05000000qAZlAAM';

    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Opportunity op = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(op, FORMA_DE_PAGAMENTO, true);
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, PRECO);
        insert pbe;
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        insert quoteLine;
    }

    @isTest 
    static void obterPorListaDeIDsCotacao() {
        List<String> listaQuoteIds = new List<String>();
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        listaQuoteIds.add(cotacao.Id);

        Test.startTest();
        List<SBQQ__QuoteLine__c> listaResposta = new QuoteLineRepository().obterPorCotacao(listaQuoteIds);
        Test.stopTest();

        System.assert(listaResposta !=null);

    }
    
    @isTest
    static void obterPorId() {
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        
        Test.startTest();
        SBQQ__QuoteLine__c quoteLineResponse = new QuoteLineRepository().obterPorId(quoteLine.Id);
        Test.stopTest();
        
        System.assert(quoteLineResponse != null);
    }
    
    @isTest
    static void obterPorQuoteIdEProductCode_Test() {
         SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        
        Test.startTest();
        SBQQ__QuoteLine__c quoteLineResponse = new QuoteLineRepository().obterPor(cotacao.Id, 'BASICODUPLO');
        Test.stopTest();
        
        System.assert(quoteLineResponse != null);
    }
    
    @isTest
    static void obterPorId_FAIL() {
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        
        Test.startTest();
        SBQQ__QuoteLine__c quoteLineResponse = new QuoteLineRepository().obterPorId(ID_INEXISTENTE);
        Test.stopTest();
        
        System.assert(quoteLineResponse == null);
    }
    
    @isTest
    static void obterPorQuoteIdEProductCode_FAIL() {
         SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        
        Test.startTest();
        SBQQ__QuoteLine__c quoteLineResponse = new QuoteLineRepository().obterPor(cotacao.Id, 'PRODUTOINEXISTENTE');
        Test.stopTest();
        
        System.assert(quoteLineResponse == null);
    }

    @isTest
    static void obterPorIdsTest() {
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();

        Test.startTest();
        List<SBQQ__QuoteLine__c> linhas = new QuoteLineRepository().obterPorIds(new Set<Id>{quoteLine.Id});
        Test.stopTest();

        System.assert(!linhas.isEmpty(), 'A lista não deveria ser vazia');
    }

    @isTest
    static void obterQuoteLinesSemDescontoTest() {
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();

        Test.startTest();
        List<SBQQ__QuoteLine__c> linhas = new QuoteLineRepository().obterQuoteLinesParaPreencherIdDesconto();
        Test.stopTest();

        System.assert(linhas.isEmpty(), 'A lista não deveria ser vazia');
    }
}