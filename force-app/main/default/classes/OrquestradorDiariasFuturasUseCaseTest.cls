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

        //Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);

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
}