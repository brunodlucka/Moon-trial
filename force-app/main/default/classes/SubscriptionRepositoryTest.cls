@isTest
public class SubscriptionRepositoryTest {

    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.SBQQ__SortOrder__c = 1;
        insert produto;

        Id priceBookId = Test.getStandardPricebookId();
        PriceBookEntry entradaProduto = TestUtils.criarPricebookEntry(priceBookId, produto, 200);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(cotacao, produto, entradaProduto, 7);
        linha.SBQQ__Number__c = 1;
		insert linha;
        
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, priceBookId);
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);
    }

    @isTest 
    static void obterPorIdTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SubscriptionRepository repo = new SubscriptionRepository();
        
        SBQQ__Subscription__c assinaturaResposta = repo.obterPorId(assinatura.Id);
        System.assert(assinaturaResposta != null);
        
        List<SBQQ__Subscription__c> assinaturasResposta = repo.obterPorId(new List<Id>{assinatura.Id});
        System.assert(assinaturasResposta.size() > 0);
    }
    
    @isTest 
    static void obterHistoricoPorIdTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<SBQQ__Subscription__History> assinaturaHistories = new SubscriptionRepository().obterHistoricoDa(assinatura.Id);
        System.assert(assinaturaHistories.isEmpty());//não é possível testar
    }

    @isTest
    static void testarObterAssinaturasParaCancelamentoPor() {
        SubscriptionRepository repo = new SubscriptionRepository();
        Account acc = [SELECT Id FROM Account LIMIT 1];
        List<SBQQ__Subscription__c> lista = repo.obterAssinaturasParaCancelamentoPor(new List<Id>{ acc.Id });

        System.assertNotEquals(0, lista.size());
    }

    @isTest
    static void testarObterAssinaturasValidasParaCancelamento() {
        SubscriptionRepository repo = new SubscriptionRepository();
        Account acc = [SELECT Id FROM Account LIMIT 1];

        List<SBQQ__Subscription__c> result = repo.obterAssinaturasValidasParaCancelamento(acc.Id);

        System.assertEquals(1, result.size());
    }
    
    @isTest 
    static void obterPorAccountIdTest() {
        Account account = TestUtils.obterPrimeiraContaEncontrada();
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorAccountId(account.Id);
        System.assert(!assinaturas.isEmpty());
    }

    @isTest 
    static void obterPorAccountIdCheckinTest() {
        Account account = TestUtils.obterPrimeiraContaEncontrada();
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorAccountIdCheckinEAtivosReservadosDoResgate(account.Id, Date.today(), null);
        System.assert(!assinaturas.isEmpty());
    }
    
    @isTest 
    static void obterAssinaturasRecentesPorAccountIdTest() {
        Account account = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = new SubscriptionRepository().obterAssinaturaRecentePor(account.Id);
        System.assert(assinatura != null);
    }
    
    @isTest 
    static void obterAssinaturasParaProcessoDeRetencaoTest() {
        Account account = TestUtils.obterPrimeiraContaEncontrada();
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterAssinaturasParaProcessoDeRetencao(account.Id);
        System.assert(!assinaturas.isEmpty());
    }

    @isTest 
    static void obterPorContaTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Account contaTeste = TestUtils.obterPrimeiraContaEncontrada();
        List<SBQQ__Subscription__c> assinaturasResposta = new SubscriptionRepository().obterPor(contaTeste.Id);
        System.assert(!assinaturasResposta.isEmpty());
    }

    @isTest
    static void obterDoContratoFilhoTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        List<SBQQ__Subscription__c> assinaturasResposta = new SubscriptionRepository().obterDoContratoFilho(contratoFilho.Id);
        System.assert(!assinaturasResposta.isEmpty());
    }
    
    @isTest
    static void obterPorCotacaoTest() {
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__Subscription__c assinatura = new SubscriptionRepository().obterPorCotacao(quote.Id);
        System.assert(assinatura != null);
    }

    @isTest
    static void obterPorProductItemTest(){
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();

        List<SBQQ__Subscription__c> assinaturasResposta = new SubscriptionRepository().obterPorProductItem(new List<String>{quoteLine.IdVindiItemAssinatura__c});

        System.assert(!assinaturasResposta.isEmpty());
    }

    @isTest
    static void obterPorLinhasDeCotacaoTest(){
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();

        List<SBQQ__Subscription__c> assinaturasResposta = new SubscriptionRepository().obterPorLinhasDeCotacao(new Set<Id>{quoteLine.Id});

        System.assert(!assinaturasResposta.isEmpty());
    }

    @isTest
    static void obterPorLinhasDeCotacaoMigracaoRESAPTest(){
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();

        List<SBQQ__Subscription__c> assinaturasResposta = new SubscriptionRepository().obterPorLinhasDeCotacaoMigracaoReSAP(new Set<Id>{quoteLine.Id});

        System.assert(!assinaturasResposta.isEmpty());
    }

    @isTest
    public static void obterAssinaturasSemParcelasSapNaLinhaDeCotacaoOriginalTest() {

        List<SBQQ__Subscription__c> assinaturasResposta = new SubscriptionRepository().obterAssinaturasSemParcelasSap();

        System.assert(!assinaturasResposta.isEmpty());
    }

    @isTest
    public static void obterListaVaziaDeAssinaturaTest() {

        //prepare
        SBQQ__QuoteLine__c quote = [SELECT Id from SBQQ__QuoteLine__c LIMIT 1];

        quote.DocEntry__c = '12345';
        quote.DocNum__c = '23456';
        quote.TransNum__c = '34567';

        update quote;

        //act
        List<SBQQ__Subscription__c> assinaturasResposta = new SubscriptionRepository().obterAssinaturasSemParcelasSap();

        //assert
        
        System.assert(assinaturasResposta.isEmpty());
    }

    @isTest 
    static void obterAssinaturasVigentesPorContaTest() {
        Account account = TestUtils.obterPrimeiraContaEncontrada();
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterAssinaturasVigentesPorConta(account.Id);
        System.assert(assinaturas != null);
    }

    @isTest 
    static void obterIdsAssinaturasProrrogadasPorContaTest() {
        Account account = TestUtils.obterPrimeiraContaEncontrada();
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterIdsAssinaturasProrrogadasPorConta(account.Id);
        System.assert(assinaturas != null);
    }

    @isTest 
    static void obterAssinaturasComDiariasVigentesTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Set<Id> assinaturaIds = new Set<Id> { assinatura.Id };
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterAssinaturasComDiariasVigentes(assinaturaIds);
        System.assert(assinaturas != null);
    }

    @isTest
    static void obterAssinaturaComAtivosExpiradosTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterAssinaturaComAtivosExpirados(assinatura.Id);
        Test.stopTest();

        System.assert(assinaturas != null);
    }

    @isTest
    static void obterPorIdComAtivosNaoUtilizadosTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        SBQQ__Subscription__c sub = new SubscriptionRepository().obterPorIdComAtivosNaoUtilizados(assinatura.Id);
        Test.stopTest();

        System.assert(sub != null);
    }

    @isTest
    static void obterPorIdComAtivosLiberadosTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        SBQQ__Subscription__c sub = new SubscriptionRepository().obterPorIdComAtivosLiberados(assinatura.Id);
        Test.stopTest();

        System.assert(sub != null);
    }
}