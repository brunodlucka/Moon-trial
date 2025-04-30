@isTest
public class IntegrarIMTaxaMultaNoSAPTest {
    
    @TestSetup
    static void makeData() {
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

        Item_de_manutencao__c itemTaxa = factory.definirItemDeProrrogacao(3, 300, 100, '123123');
        itemTaxa.DataCriacaoVindi__c = System.today();
        insert itemTaxa;
        
        Item_de_manutencao__c itemMulta = factory.definirItemDeMulta(3, 300, 1);
        itemMulta.DataCriacaoVindi__c = System.today();
        insert itemMulta;
    }

    @isTest
    public static void deveIntegrarItensDeManutencaoTaxaMultaNoSAPComSucessoTest() {
        List<Item_de_manutencao__c> itensManut = obterItensParaIntegrar();

        Test.startTest();
        new IntegrarIMTaxaMultaNoSAP(itensManut).executar();
        Test.stopTest();

        List<Item_de_manutencao__c> itensAfter = [SELECT Id FROM Item_de_manutencao__c];

        System.assertEquals(2, itensAfter.size());
    }

    private static List<Item_de_manutencao__c> obterItensParaIntegrar() {
        return [SELECT 
                    Id,
                    Name,
                    DataCriacaoVindi__c,
                    Conta__c,
                    Assunto__r.Name,
                    Assinatura__r.Name,
                    Assinatura__r.SBQQ__SubscriptionStartDate__c,
                    Assinatura__r.SBQQ__EndDate__c,
                    Assinatura__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    Assinatura__r.SBQQ__Account__r.Id_SAP_txt__c,
                    Assinatura__r.SBQQ__Account__r.Id_SAP__c,
                    Assinatura__r.SBQQ__Contract__r.Data_do_ultimo_vencimento__c,
                    Assinatura__r.SBQQ__Contract__r.ContractNumber,
                    Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    Assinatura__r.SBQQ__Contract__r.StartDate,
                    Assinatura__r.SBQQ__Contract__r.EndDate,
                    Assinatura__r.SBQQ__Product__r.Categoria_SAP__c,
                    Assinatura__r.SBQQ__Product__r.Control_Account__c,
                    Caso__r.CreatedDate,
                    Caso__r.Quant_de_meses_prorrogados__c,
                    RecordTypeId,
                    CiclosTotais__c,
                    Valor__c,
                    ValorTotal__c,
                    DocEntry__c,
                    DocNum__c,
                    TransNum__c
                FROM Item_de_manutencao__c];
    }
}