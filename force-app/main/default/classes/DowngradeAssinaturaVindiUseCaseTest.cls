/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe de Teste da DowngradeAssinaturaVindiUseCase
 * @Data: 23/12/2021
 */

@isTest
public class DowngradeAssinaturaVindiUseCaseTest {

    @testSetup
    public static void criarDadosTesteConsulta() {

        TriggerFlow__c assinaturaTrigger = new TriggerFlow__c();
        assinaturaTrigger.SBQQ_Subscription_Trigger__c = true;
        assinaturaTrigger.Assinatura_Flow__c = false;
        insert assinaturaTrigger;

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '585009';
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Id bookPadraoId = Test.getStandardPricebookId();

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        Product2 produtoBasicoDuplo = TestUtils.criarProdutoBasicoDuplo();
        produtoBasicoDuplo.IdVindi__c = '160010';
        insert produtoBasicoDuplo;

        Product2 produtoCompletoDuplo = TestUtils.criarProdutoCompletoDuplo();
        produtoCompletoDuplo.IdVindi__c = '172758';
        insert produtoCompletoDuplo;

        Product2 produtoMulta = TestUtils.criarProdutoMulta();
        insert produtoMulta;

        Product2 produtoTaxaAdministrativo = TestUtils.criarProdutoTaxaAdministrativo();
        insert produtoTaxaAdministrativo;

        PricebookEntry pricebookEntryBasicoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoBasicoDuplo, 200);
        insert pricebookEntryBasicoDuplo;
        
        PricebookEntry pricebookEntryCompletoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoCompletoDuplo, 300);
        insert pricebookEntryCompletoDuplo;
        
        PricebookEntry pricebookEntryMulta = TestUtils.criarPricebookEntry(bookPadraoId, produtoMulta, 215);
        insert pricebookEntryMulta;
        
        SBQQ__Quote__c cotacaoAtual = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacaoAtual, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linhaCotacaoProdutoAtual;

        SBQQ__Quote__c cotacaoNova = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        cotacaoNova.SBQQ__Type__c = QuotePickListsValues.DOWNGRADE;
        insert cotacaoNova;

        SBQQ__QuoteLine__c linhaCotacaoNovaAssinaturaDowngrade = TestUtils.criarLinhaDeCotacao(cotacaoNova, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 4);
        linhaCotacaoNovaAssinaturaDowngrade.SBQQ__DefaultSubscriptionTerm__c = 8;
        linhaCotacaoNovaAssinaturaDowngrade.SBQQ__Number__c = 1;
        insert linhaCotacaoNovaAssinaturaDowngrade;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoCompletoDuplo, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 8;
        insert assinaturaAtual;

        SBQQ__Subscription__c novaAssinaturaDowngrade = TestUtils.criarAssinatura(false, conta, produtoBasicoDuplo, contratoFilho);
        novaAssinaturaDowngrade.SBQQ__QuoteLine__c = linhaCotacaoNovaAssinaturaDowngrade.Id;
        novaAssinaturaDowngrade.SBQQ__Quantity__c = 2;
        insert novaAssinaturaDowngrade;

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtualAtualizado = TestUtils.criarLinhaDeCotacao(cotacaoNova, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 1);
        linhaCotacaoProdutoAtualAtualizado.SBQQ__DefaultSubscriptionTerm__c = 8;
        linhaCotacaoProdutoAtualAtualizado.SBQQ__Number__c = 2;
        insert linhaCotacaoProdutoAtualAtualizado;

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
        caso.DiariasAlteradas__c = 1;
        caso.Assinatura__c = assinaturaAtual.Id;
        caso.Assinatura_Gerada__c = novaAssinaturaDowngrade.Id;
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
    public static void iniciarTest() {
        Log log = new Log();
        SBQQ__Subscription__c assinaturaAtual;
        SBQQ__Subscription__c assinaturaDowngrade;
        SBQQ__QuoteLine__c quoteLineDowngrade;
        SBQQ__QuoteLine__c quoteLineAtual;
        Case casoDowngrade;

        SBQQ__Quote__c quoteDowngrade = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c =: QuotePickListsValues.DOWNGRADE LIMIT 1];

        List<SBQQ__QuoteLine__c> quoteLines = new QuoteLineRepository().obterPorCotacao(new List<String> { quoteDowngrade.Id });

        for (SBQQ__QuoteLine__c qL : quoteLines) {
            if (qL.SBQQ__Number__c == 1) quoteLineDowngrade = qL;
            else if (qL.SBQQ__Number__c == 2) quoteLineAtual = qL;
        }

        assinaturaDowngrade = new SubscriptionRepository().obterPorCotacao(quoteDowngrade.Id);
        casoDowngrade = new CaseRepository().obterCasoRelacionadoPelaAssinaturaGerada(assinaturaDowngrade.Id);
        assinaturaAtual = new SubscriptionRepository().obterPorId(casoDowngrade.Assinatura__c);

        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinaturaAtual, casoDowngrade);
        Item_de_manutencao__c itemMulta = factoryItem.definirItemDeMulta(6, 600, 2);
        Item_de_manutencao__c itemAbatimentoMensalAtual = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, 2, 100, 50);
        Item_de_manutencao__c itemAbatimentoMensalMulta = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MULTA, 2, 100, 50);
        
        factoryItem = new ItemDeManutencaoFactory(assinaturaDowngrade, casoDowngrade);
        Item_de_manutencao__c itemAbatimentoMensalNovo = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, 2, 100, 50);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockPutProductVindi = new StaticResourceCalloutMock();
        mockPutProductVindi.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/813381', mockPutProductVindi);

        StaticResourceCalloutMock mockPostProductVindi = new StaticResourceCalloutMock();
        mockPostProductVindi.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mockPostProductVindi);
        
        StaticResourceCalloutMock mockPostDiscountVindi = new StaticResourceCalloutMock();
        mockPostDiscountVindi.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mockPostDiscountVindi);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new DowngradeAssinaturaVindiUseCase(assinaturaAtual, quoteLineDowngrade, itemMulta, 
                                            itemAbatimentoMensalAtual, itemAbatimentoMensalNovo, 
                                            itemAbatimentoMensalMulta, log).executar();
        Test.stopTest();

        System.assert(quoteLineDowngrade.IdVindiItemAssinatura__c != null);
    }
}