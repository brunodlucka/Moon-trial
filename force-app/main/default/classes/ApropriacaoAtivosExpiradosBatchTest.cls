@isTest
public class ApropriacaoAtivosExpiradosBatchTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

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
        linha.IdVindiItemAssinatura__c = '799523';
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);        

        Asset ativoExpirado = TestUtils.criarAtivo(false, conta, produto, assinatura);
        ativoExpirado.Status = AssetPickListsValues.EXPIRADO;
        ativoExpirado.Data_Validade_Fim__c = Date.today().addDays(-10);
        insert ativoExpirado;
    }
    
    @isTest
    public static void deveExecutarBatchDeApropriacaoDeAtivosExpiradosComSucessoTest() {
        Test.startTest();
        ApropriacaoAtivosExpiradosBatch batch = new ApropriacaoAtivosExpiradosBatch();
        Id batchJobId = Database.executeBatch(batch, 1);
        Test.stopTest();

        AsyncApexJob job = [SELECT Id FROM AsyncApexJob WHERE Id =: batchJobId];
        Assert.isNotNull(job);
    }
}