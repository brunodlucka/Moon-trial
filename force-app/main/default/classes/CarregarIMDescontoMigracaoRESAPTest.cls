@isTest
public class CarregarIMDescontoMigracaoRESAPTest {
    
    @isTest
    public static void deveCriarIMComSucessoTest() {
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

        List<DescontoProdutoAssinaturaVindiBO__b> descontosBO = new List<DescontoProdutoAssinaturaVindiBO__b>();

        DescontoProdutoAssinaturaVindiBO__b descBO = new DescontoProdutoAssinaturaVindiBO__b();
        descBO.ProcessadoNoSF__c = 'FALSE';
        descBO.DiscountId__c = '111222';
        descBO.ProductItemId__c = '222333';
        descBO.DataCriacao__c = Datetime.now();
        descBO.ClienteId__c = conta.Id;
        descBO.AssinaturaId__c = assinaturaAtual.Id;
        descBO.ValorMonetario__c = 100;
        descBO.CiclosUtilizados__c = 1;
        descBO.CiclosTotais__c = 12;
        descontosBO.add(descBO);

        descBO = new DescontoProdutoAssinaturaVindiBO__b();
        descBO.ProcessadoNoSF__c = 'FALSE';
        descBO.DiscountId__c = '333444';
        descBO.ProductItemId__c = '222333';
        descBO.DataCriacao__c = Datetime.now();
        descBO.ClienteId__c = conta.Id;
        descBO.AssinaturaId__c = assinaturaAtual.Id;
        descBO.ValorPercentual__c = 5;
        descBO.CiclosUtilizados__c = 1;
        descBO.CiclosTotais__c = 12;
        descontosBO.add(descBO);

        Test.startTest();
        new CarregarIMDescontoMigracaoRESAP(descontosBO).executar();
        Test.stopTest();

        List<Item_de_manutencao__c> itensManut = [SELECT Id FROM Item_de_manutencao__c];

        System.assert(!itensManut.isEmpty());
    }
}