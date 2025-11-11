@isTest
public class OrquestradorDiariasFuturasUseCaseTest {
    @TestSetup
    static void makeData(){

        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.SBQQ_Subscription_Trigger__c = true;
        triggerFlow.SBQQ_Quote_Trigger__c = true;
        insert triggerFlow;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;

        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;

        PricebookEntry entradaTabelaPreco = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);

        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);        
        insert quote;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco, 7);
        insert linha;
    }

    @isTest
    public static void assinaturaRenovavelCriadaTest(){

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto = [SELECT Id FROM Product2 LIMIT 1];
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c linha = TestUtils.obterPrimeiraQuoteLineEncontrada();

        Test.startTest();

            List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>();

            SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linha);
            assinatura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            assinatura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            assinatura.SBQQ__RenewalQuantity__c = 7;
            insert assinatura;
            
        Test.stopTest();
    }

    @isTest
    public static void assinaturaFuturaCriadaTest(){

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto = [SELECT Id FROM Product2 LIMIT 1];
        PricebookEntry pricebookEntry = [SELECT Id, UnitPrice FROM PricebookEntry LIMIT 1];
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__QuoteLine__c linha = TestUtils.obterPrimeiraQuoteLineEncontrada();

        SBQQ__Quote__c quoteFutura = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        quoteFutura.SBQQ__Status__c = QuotePickListsValues.DRAFT;
        quoteFutura.CotacaoFutura__c = true;
        quoteFutura.SBQQ__Type__c = QuotePickListsValues.ADICAO_DE_DIARIAS;
        insert quoteFutura;

        SBQQ__QuoteLine__c linhaFutura = TestUtils.criarLinhaDeCotacao(quoteFutura, produto, pricebookEntry, 0);
        insert linhaFutura;

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);

        Test.startTest();

            SBQQ__Subscription__c assinaturaFutura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linhaFutura);
            assinaturaFutura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinaturaFutura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinaturaFutura.SBQQ__RenewalQuantity__c = 0;
            assinaturaFutura.Status__c = SubscriptionPickListsValues.FUTURA;
            assinaturaFutura.SBQQ__Quantity__c = 4;
            assinaturaFutura.AssinaturaVigente__c = assinatura.Id;
            insert assinaturaFutura;
        Test.stopTest();
        
    }

    @isTest
    public static void ganharOportunidadeTest(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        quote.SBQQ__Opportunity2__c = oportunidade.Id;
        update quote;

        Test.startTest();
            Opportunity oportunidadeAtualizada = new OrquestradorDiariasFuturasUseCase().ganharOportunidade(quote);
        Test.stopTest();


    }
}