@isTest
public class BatchIntegrarIMTaxaMultaNoSAPTest {

    @TestSetup
    static void makeData(){
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        Account conta = new Account();
        conta.Name = 'Teste';
        conta.Celular__c = '11987875454';
        insert conta;

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        insert carta;

        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.SBQQ__Account__c = conta.Id;
        insert quote;

        SBQQ__QuoteLine__c quoteline = new SBQQ__QuoteLine__c();
        quoteLine.SBQQ__Quote__c = quote.Id;
        quoteLine.SBQQ__Product__c = produto.Id;
        quoteLine.SBQQ__PricebookEntryId__c = Test.getStandardPricebookId();
        quoteLine.SBQQ__Quantity__c  = 7;
        quoteLine.SBQQ__ListPrice__c = 700;
        quoteLine.SBQQ__NetPrice__c = 700;
        insert quoteLine;

        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__OriginalQuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__QuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__Quantity__c = 7;
        insert assinatura;

        Administracao_de_Assuntos__c admAssunto = new Administracao_de_Assuntos__c();
        admAssunto.Name = 'Teste';
        admAssunto.Status_inicial__c = 'Novo';
        admAssunto.Segmentacao_URA__c = 'Ouvidoria';
        insert admAssunto;

        Case caso = new Case();
        caso.AccountId = conta.Id;
        caso.Assunto__c = admAssunto.Id;
        caso.Quant_de_meses_prorrogados__c = 2;
        insert caso;

        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemMulta = factory.definirItemDeMulta(3, 300, 1);
        itemMulta.ValorEmAberto__c = 1;
        itemMulta.ValorTotal__c = 1;
        
        insert itemMulta;
    }

    @isTest
    public static void deveExecutarBatchComSucessoTest() {
        Test.startTest();
        BatchIntegrarIMTaxaMultaNoSAP job = new BatchIntegrarIMTaxaMultaNoSAP();
        String CRON_EXP = '20 30 8 10 2 ?';
        String jobId = System.schedule('Job - integrar IM de taxa e multa no SAP', CRON_EXP, job);
        Test.stopTest();

        CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id =: jobId];
        Assert.isNotNull(ct);
    }
}