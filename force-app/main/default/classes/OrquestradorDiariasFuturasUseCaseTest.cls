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

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
    }

    @isTest
    public static void iniciarViaTriggerTest(){


        Opportunity oportunidade = TestUtils.obterPrimeiraOportunidadeEncontrada();
        SBQQ__Quote__c quoteFutura = TestUtils.criarCotacao(oportunidade, OpportunityPickListsValues.DEBITO_CONTA, false);
        quoteFutura.SBQQ__Status__c = QuotePickListsValues.DRAFT;
        quoteFutura.CotacaoFutura__c = true;
        quoteFutura.SBQQ__Type__c = QuotePickListsValues.ADICAO_DE_DIARIAS;
        insert quoteFutura;

        oportunidade.Bypass_Validacao__c = true;
        oportunidade.StageName = OpportunityPickListsValues.FECHADOGANHO;
        oportunidade.Parecer_do_Analista__c = OpportunityPickListsValues.APROVADO;
        update oportunidade;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto = [SELECT Id FROM Product2 LIMIT 1];
        PricebookEntry pricebookEntry = [SELECT Id, UnitPrice FROM PricebookEntry LIMIT 1];
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();

        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c> ();
        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, pricebookEntry, 7);
        linhas.add(linha);

        SBQQ__QuoteLine__c linhaFutura = TestUtils.criarLinhaDeCotacao(quoteFutura, produto, pricebookEntry, 0);
        linhas.add(linhaFutura);

        insert linhas;

        Test.startTest();
            SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linha);
            assinatura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            assinatura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            assinatura.SBQQ__RenewalQuantity__c = 7;
            insert assinatura;

            quoteFutura.SBQQ__Status__c = QuotePickListsValues.APROVADA;
            update quoteFutura;

            SBQQ__Subscription__c assinaturaFutura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linhaFutura);
            assinaturaFutura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinaturaFutura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
            assinaturaFutura.SBQQ__RenewalQuantity__c = 7;
            assinaturaFutura.Status__c = SubscriptionPickListsValues.FUTURA;
            assinaturaFutura.AssinaturaVigente__c = assinatura.Id;
            insert assinaturaFutura;

            assinatura.AssinaturaFutura__c = assinaturaFutura.Id;
            update assinatura;

            SBQQ__Quote__c quote2 = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
            SBQQ__QuoteLine__c linha2 = TestUtils.criarLinhaDeCotacao(quote2, produto, pricebookEntry, 7);
            linha2.SBQQ__RenewedSubscription__c = assinatura.Id;

            SBQQ__Subscription__c novaAssinatura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linha2);
            novaAssinatura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            novaAssinatura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
            novaAssinatura.SBQQ__RenewalQuantity__c = 7;
            insert novaAssinatura;
        Test.stopTest();
    }
}