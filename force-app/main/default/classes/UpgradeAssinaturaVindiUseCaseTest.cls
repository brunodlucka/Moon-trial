@isTest
public class UpgradeAssinaturaVindiUseCaseTest{
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity oportunidade = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, false);
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;
        oportunidade.StageName = OpportunityPickListsValues.FECHADOGANHO;
        insert oportunidade;

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, FORMA_DE_PAGAMENTO, true);
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 361.68);
        insert pbe;
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        insert quoteLine;

        

        Opportunity oportunidadeAntiga = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, true);
        oportunidadeAntiga.Name = 'Opt antiga';
        SBQQ__Quote__c cotacaoAntiga = TestUtils.criarCotacao(oportunidadeAntiga, FORMA_DE_PAGAMENTO, true);

        Product2 produtoAtual = TestUtils.criarProdutoBasicoDuplo();
        produtoAtual.IdVindi__c = '172758';
        insert produtoAtual;
        
        PricebookEntry pbeAntigo = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoAtual, 361.68);
        insert pbeAntigo;
        SBQQ__QuoteLine__c quoteLineAntigo = TestUtils.criarLinhaDeCotacao(cotacaoAntiga, produtoAtual, pbeAntigo, DIARIAS);
        quoteLineAntigo.IdVindiItemAssinatura__c = '172758';
        insert quoteLineAntigo;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoAtual, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLineAntigo.Id;
        insert assinaturaAtual;

        oportunidade.Assinatura_para_Upgrade__c = assinaturaAtual.Id;
        update oportunidade;

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.name = 'AtualizarProdutoNaAssinaturaVindi';
        request2.Endpoint__c = '/product_items';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'PUT';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        insert request2;

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.name = 'AdicionarProdutoNaAssinaturaVindi';
        request3.Endpoint__c = '/product_items';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'POST';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';
        insert request3;

        Request_Parameters__c request4 = new Request_Parameters__c();
        request4.name = 'AdicionarDescontoNaAssinaturaVindi';
        request4.Endpoint__c = '/discounts';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'POST';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';
        insert request4;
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
        multiStaticMock.addRequestMock('callout:Vindi/product_items/172758', putProductItemsMock);
        multiStaticMock.addRequestMock('callout:Vindi/product_items', postProductItemsMock);
        multiStaticMock.addRequestMock('callout:Vindi/discounts', postDiscountMock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Log log = new Log();

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SBQQ__QuoteLine__c quoteLine = obterQuoteLineUpgrade();
        Product2 produtoCompletoDuplo = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =: 'COMPLETODUPLO'];

        UpgradeAssinaturaVindiUseCase.ParametrosProcesso parametros = new UpgradeAssinaturaVindiUseCase.ParametrosProcesso();
        parametros.cicloAtual = 1;
        parametros.credito = 300.0;
        parametros.mensalidadePlanoUpgrade = 500.0;
        parametros.totalCiclos = 12;

        Test.startTest();
        new UpgradeAssinaturaVindiUseCase(parametros, assinatura, quoteLine, log).executar();
        Test.stopTest();

        Assert.isNotNull(quoteLine.IdVindiItemAssinatura__c, 'O IdVindi do product item criado deve estar na linha de cotação');
    }

    private static SBQQ__QuoteLine__c obterQuoteLineUpgrade() {
        Product2 produtoCompletoDuplo = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode =: 'COMPLETODUPLO'];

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
                WHERE SBQQ__Product__c =: produtoCompletoDuplo.Id];
    }
}