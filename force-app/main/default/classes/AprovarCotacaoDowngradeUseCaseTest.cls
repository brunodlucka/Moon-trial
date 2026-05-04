@isTest
public class AprovarCotacaoDowngradeUseCaseTest {
    
    @TestSetup
    static void makeData() {
        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.SBQQ_Quote_Trigger__c = true;
        insert triggerFlow;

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

        request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ConsultarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultarParcelinhasSAP';
        request.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarCartaDeCreditoSAP';
        request.Method__c = 'POST';
        request.Endpoint__c = '/CreditNotes';
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarReconciliacaoSAP';
        request.Method__c = 'POST';
        request.Endpoint__c = '/InternalReconciliations';
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveRealizarOperacoesNaAprovacaoDaCotacaoDeDowngradeTest() {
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

        StaticResourceCalloutMock mockLoginSAP = new StaticResourceCalloutMock();
        mockLoginSAP.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSAP);

        StaticResourceCalloutMock mockAssinaturaSAP = new StaticResourceCalloutMock();
        mockAssinaturaSAP.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockAssinaturaSAP);

        StaticResourceCalloutMock mockParcelaSAP = new StaticResourceCalloutMock();
        mockParcelaSAP.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcelaSAP);

        StaticResourceCalloutMock mockGetParcelaSAP = new StaticResourceCalloutMock();
        mockGetParcelaSAP.setStaticResource('GetParcelaoComParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices(123123)', mockGetParcelaSAP);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        StaticResourceCalloutMock mockCreditNotesSAP = new StaticResourceCalloutMock();
        mockCreditNotesSAP.setStatusCode(201);
        mockCreditNotesSAP.setStaticResource('CriarCartaDeCreditoSAPSucesso');
        multiStaticMock.addRequestMock('callout:SAP/CreditNotes', mockCreditNotesSAP);

        StaticResourceCalloutMock mockReconciliacaoSAP = new StaticResourceCalloutMock();
        mockReconciliacaoSAP.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacaoSAP);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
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

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacaoAtual, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.DocEntry__c = '123123';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        linhaCotacaoProdutoAtual.SBQQ__Number__c = 3;
        insert linhaCotacaoProdutoAtual;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoCompletoDuplo, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.QuoteLineAnterior__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 8;
        insert assinaturaAtual;

        SBQQ__Quote__c novaCotacao = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        novaCotacao.SBQQ__Status__c = QuotePickListsValues.DRAFT;
        novaCotacao.SBQQ__Type__c = QuotePickListsValues.DOWNGRADE;
        novaCotacao.SBQQ__LastCalculatedOn__c = Datetime.now();
        insert novaCotacao;

        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>();

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtualAtualizado = TestUtils.criarLinhaDeCotacao(novaCotacao, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 1);
        linhaCotacaoProdutoAtualAtualizado.SBQQ__DefaultSubscriptionTerm__c = 12;
        linhaCotacaoProdutoAtualAtualizado.SBQQ__Number__c = 2;
        linhaCotacaoProdutoAtualAtualizado.DocEntry__c = '123123';
        linhas.add(linhaCotacaoProdutoAtualAtualizado);

        SBQQ__QuoteLine__c linhaCotacaoProdutoDowngrade = TestUtils.criarLinhaDeCotacao(novaCotacao, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 4);
        linhaCotacaoProdutoDowngrade.SBQQ__DefaultSubscriptionTerm__c = 12;
        linhaCotacaoProdutoDowngrade.SBQQ__Number__c = 1;
        linhaCotacaoProdutoDowngrade.DocEntry__c = '123123';
        linhas.add(linhaCotacaoProdutoDowngrade);

        insert linhas;

        SBQQ__Subscription__c novaAssinaturaDowngrade = TestUtils.criarAssinatura(false, conta, produtoBasicoDuplo, contratoFilho);
        novaAssinaturaDowngrade.SBQQ__Quantity__c = 8;
        novaAssinaturaDowngrade.SBQQ__QuoteLine__c = linhaCotacaoProdutoDowngrade.Id;
        novaAssinaturaDowngrade.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoDowngrade.Id;
        insert novaAssinaturaDowngrade;        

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
        caso.Assinatura_Gerada__c = novaAssinaturaDowngrade.Id;
        caso.DiariasAlteradas__c = 1;
        caso.Credito__c = 0;
        insert caso;

        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(novaAssinaturaDowngrade, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeMulta(8, 30, 4);
        insert itemDeManutencao;

        Test.getEventBus().deliver();
        Test.stopTest();

        SBQQ__Quote__c cotUpdate = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c =: QuotePickListsValues.DOWNGRADE LIMIT 1];        

        SBQQ__QuoteLine__c linhaCotDowngrade = [SELECT Id, DocEntry__c, DocNum__c, TransNum__c, IdVindiItemAssinatura__c
                                                FROM SBQQ__QuoteLine__c WHERE SBQQ__Number__c = 1 AND SBQQ__Quote__c =: cotUpdate.Id];
        
        Assert.isNotNull(linhaCotDowngrade);
<<<<<<< HEAD
        // Assert.isNotNull(linhaCotDowngrade.DocEntry__c);
        // Assert.isNotNull(linhaCotDowngrade.DocNum__c);
        // Assert.isNotNull(linhaCotDowngrade.TransNum__c);
        // Assert.isNotNull(linhaCotDowngrade.IdVindiItemAssinatura__c);
=======
        Assert.isNotNull(linhaCotDowngrade.DocEntry__c);
        Assert.isNotNull(linhaCotDowngrade.DocNum__c);
        Assert.isNotNull(linhaCotDowngrade.TransNum__c);
        Assert.isNotNull(linhaCotDowngrade.IdVindiItemAssinatura__c);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}