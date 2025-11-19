@isTest
public with sharing class BatchMigracaoDiariasFuturasTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;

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
    public static void testeComQueryPadrao(){
        Test.startTest();
            BatchMigracaoDiariasFuturas meuBatch = new BatchMigracaoDiariasFuturas(10);
            Database.executeBatch(meuBatch,5);
        Test.stopTest();
    }

    @isTest 
    public static void testeComQueryAlternativa(){

        String query = 'SELECT Id,'+
                    ' Id_Multa_Vindi__c,'+
                    ' AssinaturaFutura__c,'+
                    ' DiariasNaoUtilizadas__c,'+
                    ' Name,'+
                    ' QuoteId__c,'+
                    ' UnitPrice_SAP__c,'+
                    ' SBQQ__ProductName__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Quantity__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Product__r.Control_Account__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Product__r.Categoria_SAP__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Product__r.IdSAP__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__ListTotal__c,'+
                    ' DiariasUtilizadas__c,'+
                    ' Quant_total_de_prorrogacoes__c,'+
                    ' Quant_total_de_meses_prorrogados__c,'+
                    ' SBQQ__StartDate__c,'+
                    ' SBQQ__EndDate__c,'+
                    ' SBQQ__Contract__c,'+
                    ' SBQQ__QuoteLine__c,'+
                    ' SBQQ__OriginalQuoteLine__c,'+
                    ' SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__r.AssinaturaFutura__c,'+
                    ' Valor_do_desconto_por_diaria__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__ListPrice__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__NetPrice__c,'+
                    ' Status__c,'+
                    ' SBQQ__Product__r.IdVindi__c,'+
                    ' SBQQ__Product__r.Name,'+
                    ' SBQQ__Product__r.Control_Account__c,'+
                    ' SBQQ__Product__r.IdSAP__c,'+
                    ' SBQQ__Product__r.Valor_Maximo__c,'+
                    ' SBQQ__Account__c,'+
                    ' SBQQ__Account__r.Name,'+
                    ' SBQQ__Account__r.Email__c,'+
                    ' SBQQ__Account__r.Id_Assinatura_Vindi__c,'+
                    ' SBQQ__Account__r.Id_Vindi__c,'+
                    ' SBQQ__Account__r.Id_SAP__c,'+
                    ' SBQQ__Account__r.Id_SAP_txt__c,'+
                    ' SBQQ__Account__r.Type,'+
                    ' SBQQ__ProductSubscriptionType__c,'+
                    ' SBQQ__Contract__r.Id,'+
                    ' SBQQ__Contract__r.ContractNumber,'+
                    ' SBQQ__Contract__r.ID_Assinatura_SAP__c,'+
                    ' SBQQ__Contract__r.StartDate,'+
                    ' SBQQ__Contract__r.EndDate,'+
                    ' SBQQ__Contract__r.Meses_de_congelamento__c,'+
                    ' SBQQ__Contract__r.Data_inicio_congelamento__c,'+
                    ' SBQQ__Contract__r.Data_do_ultimo_vencimento__c,'+
                    ' SBQQ__Contract__r.Status,'+
                    ' SBQQ__SubscriptionType__c,'+
                    ' SBQQ__RenewalQuantity__c,'+
                    ' SBQQ__RenewedDate__c,'+
                    ' SBQQ__SubscriptionEndDate__c,'+
                    ' SBQQ__SubscriptionStartDate__c,'+
                    ' SBQQ__Quantity__c,'+
                    ' SBQQ__ListPrice__c,'+
                    ' SBQQ__NetPrice__c,'+
                    ' SBQQ__Discount__c,'+
                    ' Valor_Total_Liquido_da_Assinatura__c,'+
                    ' Valor_Total_Bruto_da_Assinatura__c,'+
                    ' Valor_Mensal_da_Assinatura__c,'+
                    ' Multa__c,'+
                    ' SBQQ__QuoteLine__r.CiclosDePagamento__c,'+
                    ' SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,'+
                    ' SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__DefaultSubscriptionTerm__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,'+
                    ' SBQQ__QuoteLine__r.Id,'+
                    ' SBQQ__ProductId__c,'+
                    ' SBQQ__Product__r.Categoria_SAP__c,'+
                    ' SBQQ__Product__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Quote__c,'+
                    ' SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__NetTotal__c,'+
                    ' SBQQ__QuoteLine__r.Valor_Mensal__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,'+
                    ' SBQQ__QuoteLine__r.SBQQ__Product__r.IdVindi__c,'+
                    ' SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c,'+
                    ' CreatedDate,'+
                    ' SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c,'+
                    ' SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c,'+
                    ' SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,'+
                    ' SBQQ__OriginalQuoteLine__r.SBQQ__Quantity__c,'+
                    ' SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c '+
                    'FROM SBQQ__Subscription__c';

        Test.startTest();
            BatchMigracaoDiariasFuturas meuBatch = new BatchMigracaoDiariasFuturas(query, 10);
            Database.executeBatch(meuBatch,5);
        Test.stopTest();
    }
}