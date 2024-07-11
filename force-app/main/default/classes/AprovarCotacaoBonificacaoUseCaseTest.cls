@isTest
public class AprovarCotacaoBonificacaoUseCaseTest {
    @testSetup
    static void setup() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, false);
        opp.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO_DIARIAS;
        insert opp;

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry entrada = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 200.0);
        insert entrada;
        
        Cupom__c cupom = new Cupom__c();
        cupom.Qntde_desconto__c = 100;
        insert cupom;

        TriggerFlow__c tf = new TriggerFlow__c();
        tf.SBQQ_Quote_Trigger__c = true;
        insert tf;
    }

    @isTest
    static void testExecutar() {        
        
        Opportunity oppt = [SELECT Id, Account.Id FROM Opportunity LIMIT 1];
        Cupom__c cupom = [SELECT Id FROM Cupom__c LIMIT 1];
        Product2 product = [SELECT Id FROM Product2 LIMIT 1];
        PricebookEntry entrada = [SELECT Id, UnitPrice FROM PricebookEntry LIMIT 1];
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(oppt, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.ADICAO_DE_DIARIAS, false);
        quote.Cupom__c = cupom.Id;
        
        Test.startTest();

            insert quote;

            SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, product, entrada, 2);
            linha.SBQQ__Discount__c = 100;
            linha.SBQQ__NetPrice__c = 0;
            insert linha;

        Test.stopTest();
        
        SBQQ__Quote__c quoteResultado = [SELECT Id, SBQQ__Status__c FROM SBQQ__Quote__c LIMIT 1];
        Opportunity oportunidadeResultado = [SELECT Id, StageName FROM Opportunity LIMIT 1];

        System.assertEquals(quoteResultado.SBQQ__Status__c, QuotePickListsValues.APROVADA, 'Cotação não foi aprovada!');
        System.assertEquals(oportunidadeResultado.StageName, OpportunityPickListsValues.FECHADOGANHO, 'Stage deveria ser Fechado e Ganho!');
    }
}