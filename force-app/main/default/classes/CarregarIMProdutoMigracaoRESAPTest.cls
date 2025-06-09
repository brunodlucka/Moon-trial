@isTest
public class CarregarIMProdutoMigracaoRESAPTest {

    @isTest
    public static void deveCarregarIMsComSucessoTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produtoCompletoDuplo = TestUtils.criarProdutoCompletoDuplo();
        produtoCompletoDuplo.IdVindi__c = '172758';
        insert produtoCompletoDuplo;

        Id bookPadraoId = Test.getStandardPricebookId();

        PricebookEntry pricebookEntryCompletoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoCompletoDuplo, 300);
        insert pricebookEntryCompletoDuplo;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        SBQQ__Quote__c cotacaoAtual = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacaoAtual, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linhaCotacaoProdutoAtual;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoCompletoDuplo, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 8;
        assinaturaAtual.DiariasNaoUtilizadas__c = 8;
        insert assinaturaAtual;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(false, direito);
        admAssunto.Id_externo__c = 'AS-0105';
        insert admAssunto;

        List<ProdutoAssinaturaVindiBO__b> produtosBO = new List<ProdutoAssinaturaVindiBO__b>();

        ProdutoAssinaturaVindiBO__b prodBO = new ProdutoAssinaturaVindiBO__b();
        prodBO.ProcessadoNoSF__c = 'FALSE';
        prodBO.ProductItemId__c = '123123';
        prodBO.DataCriacao__c = Datetime.now();
        prodBO.ClienteId__c = conta.Id;
        prodBO.AssinaturaId__c = assinaturaAtual.Id;
        prodBO.ValorEmAberto__c = 100;
        prodBO.ValorPago__c = 100;
        prodBO.ValorUnitario__c = 100;
        prodBO.Quantidade__c = 1;
        prodBO.CiclosTotais__c = 12;
        produtosBO.add(prodBO);

        prodBO = new ProdutoAssinaturaVindiBO__b();
        prodBO.ProcessadoNoSF__c = 'FALSE';
        prodBO.ProductItemId__c = '111222';
        prodBO.DataCriacao__c = Datetime.now();
        prodBO.ClienteId__c = conta.Id;
        prodBO.AssinaturaId__c = assinaturaAtual.Id;
        prodBO.ItemDeManutencao__c = 'TAXA';
        prodBO.ValorEmAberto__c = 100;
        prodBO.ValorPago__c = 100;
        prodBO.ValorUnitario__c = 100;
        prodBO.Quantidade__c = 1;
        prodBO.CiclosTotais__c = 12;
        produtosBO.add(prodBO);

        Test.startTest();
        new CarregarIMProdutoMigracaoRESAP(produtosBO).executar();
        Test.stopTest();

        List<Item_de_manutencao__c> itensManut = [SELECT Id FROM Item_de_manutencao__c];

        System.assert(!itensManut.isEmpty());
    }
}