@isTest
public class PopularBaseCalculoMigracaoPlanoTest {

    @TestSetup
    static void makeData() {
        Product2 produtoBasico = TestUtils.criarProdutoBasicoDuplo();
        insert produtoBasico;
        PricebookEntry pbEntryBasico = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoBasico, 200);
        insert pbEntryBasico;

        Product2 produtoCompleto = TestUtils.criarProdutoCompletoDuplo();
        insert produtoCompleto;
        PricebookEntry pbEntryCompleto = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoCompleto, 400);
        insert pbEntryCompleto;
    }

    @isTest
    public static void deveRecuperarValoresParaGerarBaseCalculoTest() {        
        Test.startTest();
        new PopularBaseCalculoMigracaoPlano('BASICODUPLO', 'COMPLETODUPLO', 0).iniciar();
        Test.stopTest();

        List<Log__c> logs = [SELECT Id FROM Log__c];

        System.assert(logs.isEmpty());
    }
}