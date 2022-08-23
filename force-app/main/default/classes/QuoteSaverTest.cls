@isTest
public class QuoteSaverTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, true);

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, FORMA_DE_PAGAMENTO, true);
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 361.68);
        insert pbe;
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        insert quoteLine;
    }
    @isTest
    static void QuoteSaverFuncaoTest(){
        QuoteModel quoteModelTest = new QuoteModel();
        quoteModelTest.record = TestUtils.obterPrimeiraCotacaoEncontrada();

        Test.startTest();
        QuoteModel quoteModelReturnTest = new QuoteSaver().save(quoteModelTest);
        Test.stopTest();

        System.assertEquals(quoteModelTest.record.Id, quoteModelReturnTest.record.Id);
    }
}