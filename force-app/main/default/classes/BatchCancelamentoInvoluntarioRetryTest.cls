@isTest
public class BatchCancelamentoInvoluntarioRetryTest {

    @TestSetup
    static void makeData() {

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(false);
        conta.Cancelamento_Involuntario_Retry__c = true;
        insert conta;
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        List<Item_de_manutencao__c> listItensDeManutencao = new List<Item_de_manutencao__c>();
        
        Item_de_manutencao__c itemDeManutMulta = new Item_de_manutencao__c();
        itemDeManutMulta.Assinatura__c = assinatura.Id;
        itemDeManutMulta.Conta__c = conta.Id;
        itemDeManutMulta.Caso__c = caso.Id;
        itemDeManutMulta.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA;
        itemDeManutMulta.Valor__c = 200;
        itemDeManutMulta.Cancelamento_Involuntario_Retry__c = true;
        listItensDeManutencao.add(itemDeManutMulta);

        Item_de_manutencao__c itemDeManutDiariasUtilizadas = new Item_de_manutencao__c();
        itemDeManutDiariasUtilizadas.Assinatura__c = assinatura.Id;
        itemDeManutDiariasUtilizadas.Conta__c = conta.Id;
        itemDeManutDiariasUtilizadas.Caso__c = caso.Id;
        itemDeManutDiariasUtilizadas.RecordTypeId = ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS;
        itemDeManutDiariasUtilizadas.Valor__c = 500;
        itemDeManutDiariasUtilizadas.Cancelamento_Involuntario_Retry__c = true;
        listItensDeManutencao.add(itemDeManutDiariasUtilizadas);

        insert listItensDeManutencao;        
    }

    @isTest
    static void testBatch() {
        test.startTest();
        BatchCancelamentoInvoluntarioRetry cancelamentoRetry = new BatchCancelamentoInvoluntarioRetry();
        Database.executeBatch(cancelamentoRetry, 1);
        test.stopTest();

        Item_de_manutencao__c item = [SELECT Id, Cancelamento_Involuntario_Retry__c FROM Item_de_manutencao__c LIMIT 1];

        Assert.areEqual(false, item.Cancelamento_Involuntario_Retry__c);
    }
}