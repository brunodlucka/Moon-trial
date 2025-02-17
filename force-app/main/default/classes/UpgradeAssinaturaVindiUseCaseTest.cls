@isTest
public class UpgradeAssinaturaVindiUseCaseTest{
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '585009';
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Id bookPadraoId = Test.getStandardPricebookId();

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        Product2 produtoMulta = TestUtils.criarProdutoMulta();
        insert produtoMulta;
        
        Product2 produtoBasicoDuplo = TestUtils.criarProdutoBasicoDuplo();
        produtoBasicoDuplo.IdVindi__c = '160010';
        insert produtoBasicoDuplo;

        Product2 produtoCompletoDuplo = TestUtils.criarProdutoCompletoDuplo();
        produtoCompletoDuplo.IdVindi__c = '172758';
        insert produtoCompletoDuplo;

        Product2 produtoTaxaAdministrativo = TestUtils.criarProdutoTaxaAdministrativo();
        insert produtoTaxaAdministrativo;

        PricebookEntry pricebookEntryBasicoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoBasicoDuplo, 200);
        insert pricebookEntryBasicoDuplo;
        
        PricebookEntry pricebookEntryCompletoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoCompletoDuplo, 300);
        insert pricebookEntryCompletoDuplo;

        PricebookEntry pricebookEntryMulta = TestUtils.criarPricebookEntry(bookPadraoId, produtoMulta, 215);
        insert pricebookEntryMulta;
        
        SBQQ__Quote__c cotacaoAtual = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        cotacaoAtual.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        cotacaoAtual.SBQQ__Type__c = QuotePickListsValues.ADESAO;
        insert cotacaoAtual;

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacaoAtual, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.DocEntry__c = '123123';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linhaCotacaoProdutoAtual;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoBasicoDuplo, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.QuoteLineAnterior__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 7;
        insert assinaturaAtual;

        SBQQ__Quote__c novaCotacao = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        novaCotacao.SBQQ__Status__c = QuotePickListsValues.DRAFT;
        novaCotacao.SBQQ__Type__c = QuotePickListsValues.UPGRADE;
        novaCotacao.SBQQ__LastCalculatedOn__c = Datetime.now();
        insert novaCotacao;

        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>();

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtualAtualizado = TestUtils.criarLinhaDeCotacao(novaCotacao, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 3);
        linhaCotacaoProdutoAtualAtualizado.SBQQ__DefaultSubscriptionTerm__c = 12;
        linhaCotacaoProdutoAtualAtualizado.SBQQ__Number__c = 2;
        linhaCotacaoProdutoAtualAtualizado.DocEntry__c = '123123';
        linhas.add(linhaCotacaoProdutoAtualAtualizado);

        SBQQ__QuoteLine__c linhaCotacaoProdutoUpgrade = TestUtils.criarLinhaDeCotacao(novaCotacao, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 4);
        linhaCotacaoProdutoUpgrade.SBQQ__DefaultSubscriptionTerm__c = 11;
        linhaCotacaoProdutoUpgrade.SBQQ__Number__c = 1;
        linhas.add(linhaCotacaoProdutoUpgrade);

        insert linhas;

        SBQQ__Subscription__c novaAssinaturaUpgrade = TestUtils.criarAssinatura(false, conta, produtoCompletoDuplo, contratoFilho);
        novaAssinaturaUpgrade.SBQQ__Quantity__c = 4;
        novaAssinaturaUpgrade.SBQQ__QuoteLine__c = linhaCotacaoProdutoUpgrade.Id;
        novaAssinaturaUpgrade.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoUpgrade.Id;
        insert novaAssinaturaUpgrade;        

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;

        Case caso = new Case();
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Status = 'Novo';
        caso.Assunto__c = admAssunto.Id;
        caso.Categoria__c = 'Automático';
        caso.Origin = 'Email';  
        caso.Tipo_de_atendimento__c = 'Ativo';
        caso.Protocolo__c = protocol.Id;
        caso.Assinatura__c = assinaturaAtual.Id;
        caso.Assinatura_Gerada__c = novaAssinaturaUpgrade.Id;
        caso.DiariasAlteradas__c = 1;
        caso.Credito__c = 0;
        insert caso;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AtualizarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void atualizarQuantidadeDoProdutoAtualCalloutTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock putProductItemsMock = new StaticResourceCalloutMock();
        putProductItemsMock.setStaticResource('PutProductItemsResource');
        StaticResourceCalloutMock postProductItemsMock = new StaticResourceCalloutMock();
        postProductItemsMock.setStaticResource('PostProductItemsResource');
        StaticResourceCalloutMock postDiscountMock = new StaticResourceCalloutMock();
        postDiscountMock.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/813381', putProductItemsMock);
        multiStaticMock.addRequestMock('callout:Vindi/product_items', postProductItemsMock);
        multiStaticMock.addRequestMock('callout:Vindi/discounts', postDiscountMock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Log log = new Log();

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SBQQ__QuoteLine__c quoteLine = obterQuoteLineUpgrade();
        Case casoUpgrade = TestUtils.obterPrimeiroCasoEncontrado();

        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinatura, casoUpgrade);

        Item_de_manutencao__c itemAbatMensalAtual = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, 2, 200, 100);
        insert itemAbatMensalAtual;

        Item_de_manutencao__c itemAbatMensalNovo = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, 2, 200, 100);
        insert itemAbatMensalNovo;    

        Test.startTest();
        new UpgradeAssinaturaVindiUseCase(assinatura, quoteLine, itemAbatMensalAtual, itemAbatMensalNovo, log).executar();
        Test.stopTest();

        Assert.isNotNull(quoteLine.IdVindiItemAssinatura__c, 'O IdVindi do product item criado deve estar na linha de cotação');
    }

    private static SBQQ__QuoteLine__c obterQuoteLineUpgrade() {
        return [SELECT ID,
                SBQQ__Quote__c,
                SBQQ__Product__c,
                SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                SBQQ__PricebookEntryId__c,
                IdVindiItemAssinatura__c,
                SBQQ__Quantity__c,
                SBQQ__DefaultSubscriptionTerm__c,
                SBQQ__Product__r.IdVindi__c,
                SBQQ__Product__r.IdSAP__c,
                SBQQ__TotalDiscountAmount__c,
                SBQQ__ListPrice__c,
                IdVindiItemAssinaturaDesconto__c,
                SBQQ__Product__r.Categoria_SAP__c,
                DocEntry__c,
                DocNum__c,
                TransNum__c,
                SBQQ__Product__r.Control_Account__c,
                SBQQ__NetPrice__c,
                CiclosDePagamento__c,
                Ciclos_totais_Legado__c,
                Ciclos_passado_Legado__c,
                Ciclos_criados_Vindi__c
                FROM SBQQ__QuoteLine__c 
                WHERE SBQQ__Number__c = 1];
    }
}