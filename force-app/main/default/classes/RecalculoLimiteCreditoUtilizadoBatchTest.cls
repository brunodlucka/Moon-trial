@isTest
public with sharing class RecalculoLimiteCreditoUtilizadoBatchTest {
    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(false);
        conta.Type = 'Cliente';
        insert conta;

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);

    }

    @isTest 
    public static void executeTest(){
        Test.startTest();
            Database.executeBatch(new RecalculoLimiteDeCreditoUtilizadoBatch());
        Test.stopTest();
    }
}