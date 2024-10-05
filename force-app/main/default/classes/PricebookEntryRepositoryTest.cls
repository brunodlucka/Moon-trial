@isTest 
public class PricebookEntryRepositoryTest {
    public static final Decimal PRECO = 30.0;
    public static final String PRODUCT_CODE_INEXISTENTE = 'BASICOEXTREME';

    @TestSetup
    static void criarDados() {        

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pb = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, PRECO);
        insert pb;
    }

    @isTest
    static void obterProdutosSiteTeste(){
        Test.startTest();
            List<PricebookEntry> listaProdutos = new PricebookEntryRepository().obterProdutosSite();
        Test.stopTest();
    }
    
    @isTest
    static void obterPorPriceBookEntryId(){
        Product2 produto = [SELECT Id, ProductCode FROM Product2];
        id pbeid = [SELECT id FROM PriceBookEntry WHERE ProductCode =:produto.ProductCode].id;
        Test.startTest();
        PricebookEntry pbe = new PricebookEntryRepository().obterPor(pbeid);
        Test.stopTest();
        
        System.assert(pbe != null);
    }

    @isTest
    static void obterProdutosParaMontrealComPriceBookId() {

        Test.startTest();
        List<PricebookEntry> listaPB = new PricebookEntryRepository().obterProdutosParaMontreal(Test.getStandardPricebookId());
        Test.stopTest();

        System.assert(listaPB != null);
    }

    @isTest
    static void obterProdutosParaMontrealComPriceBookIdEProductCode() {
        Product2 produto = [SELECT Id, ProductCode FROM Product2];

        Test.startTest();
        PricebookEntry priceBookresposta = new PricebookEntryRepository().obterPor(Test.getStandardPricebookId(), produto.ProductCode);
        Test.stopTest();

        System.assert(priceBookresposta != null);
    }

    @isTest
    static void obterProdutosParaMontrealComPriceBookIdEProductCode_FAIL() {

        Test.startTest();
        PricebookEntry priceBookresposta = new PricebookEntryRepository().obterPor(Test.getStandardPricebookId(), PRODUCT_CODE_INEXISTENTE);
        Test.stopTest();

        System.assert(priceBookresposta == null);
    }

    @IsTest
    public static void obterPorPriceBookEProdutoIdsTest() {
        Product2 produto = [SELECT Id FROM Product2];

        Test.startTest();
        PricebookEntry priceBookresposta = new PricebookEntryRepository().obterPorPriceBookIdAndProduct2Id(Test.getStandardPricebookId(), produto.Id);
        Test.stopTest();

        Assert.isNotNull(priceBookresposta);
    }

    
    @IsTest
    public static void obterPorProdutoNoCatalogoStandardTest() {
        Product2 produto = [SELECT Id FROM Product2];

        Test.startTest();
        PricebookEntry priceBookresposta = new PricebookEntryRepository().obterPorProdutoNoCatalogoStandard(produto.Id);
        Test.stopTest();

        Assert.isNull(priceBookresposta);
    }
    

}