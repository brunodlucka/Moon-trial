@isTest
public class ReducaoAssinaturaAsyncUseCaseTest {

    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Product2 multa = TestUtils.criarProdutoMulta();
        insert multa;

        Product2 produtoTaxaAdm = TEstutils.criarProdutoTaxaAdministrativo();
        insert produtoTaxaAdm;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, false);
        quote.CasoManutencao__c = caso.Id;
        insert quote;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry book = TestUtils.criarPricebookEntry(catalogoPadraoId, produto, 300.90);
        insert book;

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(quote, produto, book, 7);
        insert linhaCotacao;

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.IdVindiFatura__c = null;
        insert resgate;    
        
        Carta_de_Credito__c carta1 = TestUtils.criarCartaDeCredito(caso, 200);
        carta1.DocEntry_SAP__c = '123123';
        insert carta1;
        
        Resgate_de_Credito__c resgateCred = TestUtils.criarResgateDeCredito(resgate, carta1, conta, 200, false);
        resgateCred.RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE;
        insert resgateCred;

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

        request = new Request_Parameters__c();
        request.Name = 'ConsultarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments';
        request.Method__c = 'GET';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CancelarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments({id})/CancelbyCurrentSystemDate';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

<<<<<<< HEAD
=======
        request = new Request_Parameters__c();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Method__c = 'GET';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Vindi';
        request.Content_Type__c = 'application/json';
        requests.add(request);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        insert requests;
    }


    @isTest
    public static void deveRealizarOperacoesAsyncReducaoDeDiariasComSucessoTest() {
        createMockServices();

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        
        SBQQ__QuoteLine__c linha = TestUtils.obterPrimeiraQuoteLineEncontrada();
        linha.SBQQ__DefaultSubscriptionTerm__c = 12;
        linha.IdVindiItemAssinatura__c = '813381';
        linha.DocEntry__c = '123123';
        linha.SBQQ__Number__c = 1;
        update linha;

        assinatura.SBQQ__QuoteLine__c = linha.Id;
        assinatura.QuoteLineAnterior__c = linha.Id;
        assinatura.SBQQ__OriginalQuoteLine__c = linha.Id;
        update assinatura;

        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinatura, caso);

        Item_de_manutencao__c itemMulta = factoryItem.definirItemDeMulta(5, 1000, 2);
        insert itemMulta;

        Carta_de_Credito__c cartaCredito = [SELECT Id FROM Carta_de_Credito__c LIMIT 1];
        Item_de_manutencao__c itemValoresPagos = factoryItem.definirItemValoresPagos(500, 1, 3, 100);
        itemValoresPagos.CartaDeCredito__c = cartaCredito.Id;
        insert itemValoresPagos;

        Item_de_manutencao__c itemDiariasReduzidas = factoryItem.definirItemDiariasReduzidas(200, 2, 2, 12);
        insert itemDiariasReduzidas;

        Item_de_manutencao__c itemAbatMensal = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, 5, 100, 20);
        insert itemAbatMensal;

        Item_de_manutencao__c descRetencao = factoryItem.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, 5, 200, 6, 40);
        descRetencao.DocEntry__c = '123123';
        insert descRetencao;

        Test.startTest();
<<<<<<< HEAD
        ReducaoAssinaturaAsyncUseCase.ReducaoAssinaturaAsync useCase = new ReducaoAssinaturaAsyncUseCase.ReducaoAssinaturaAsync(linha.SBQQ__Quote__c);
        useCase.executar();
=======
        ReducaoAssinaturaAsyncUseCase.executarAsync(linha.SBQQ__Quote__c);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Test.stopTest();

        SBQQ__Subscription__c subComDocEntry = [SELECT Id, SBQQ__QuoteLine__r.DocEntry__c FROM SBQQ__Subscription__c WHERE Id =: assinatura.Id];
        System.assert(subComDocEntry.SBQQ__QuoteLine__r.DocEntry__c != null);
    }

    private static void createMockServices() {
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
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(621079)', mockAssinaturaSAP);

        StaticResourceCalloutMock mockParcelaSAP = new StaticResourceCalloutMock();
        mockParcelaSAP.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcelaSAP);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        StaticResourceCalloutMock mockGetParcelaSAP = new StaticResourceCalloutMock();
        mockParcelaSAP.setStaticResource('GetParcelaoComParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices(123123)', mockParcelaSAP);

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

        StaticResourceCalloutMock mockGetIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockGetIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments(123123)', mockGetIncomingPaymentsSAP);

        StaticResourceCalloutMock mockCancelIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockCancelIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        mockCancelIncomingPaymentsSAP.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments(123123)/CancelbyCurrentSystemDate', mockCancelIncomingPaymentsSAP);

<<<<<<< HEAD
=======
        StaticResourceCalloutMock mockGetPeriodosVindi = new StaticResourceCalloutMock();
        mockGetPeriodosVindi.setStaticResource('GetConsultaPeriodosVindi');
        mockGetPeriodosVindi.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A566857+AND+billing_at%3C%3D' + String.valueOf(System.today()) + '&sort_by=cycle&sort_order=desc&per_page=1', mockGetPeriodosVindi);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }
}