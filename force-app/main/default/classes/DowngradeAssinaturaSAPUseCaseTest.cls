@isTest
public class DowngradeAssinaturaSAPUseCaseTest {
    
    @TestSetup
    static void makeData() {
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
        linhaCotacaoProdutoAtual.DocEntry__c = '123123';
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
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.QuoteLineAnterior__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 8;
        insert assinaturaAtual;

        SBQQ__Subscription__c novaAssinaturaDowngrade = TestUtils.criarAssinatura(false, conta, produtoBasicoDuplo, contratoFilho);
        novaAssinaturaDowngrade.SBQQ__QuoteLine__c = linhaCotacaoNovaAssinaturaDowngrade.Id;
        novaAssinaturaDowngrade.SBQQ__OriginalQuoteLine__c = linhaCotacaoNovaAssinaturaDowngrade.Id;
        novaAssinaturaDowngrade.SBQQ__Quantity__c = 2;
        insert novaAssinaturaDowngrade;

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtualAtualizado = TestUtils.criarLinhaDeCotacao(cotacaoNova, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 1);
        linhaCotacaoProdutoAtualAtualizado.SBQQ__DefaultSubscriptionTerm__c = 8;
        linhaCotacaoProdutoAtualAtualizado.SBQQ__Number__c = 2;
        linhaCotacaoProdutoAtualAtualizado.DocEntry__c = '123123';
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
        caso.Assinatura__c = assinaturaAtual.Id;
        caso.Assinatura_Gerada__c = novaAssinaturaDowngrade.Id;
        insert caso;

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.IdVindiFatura__c = null;
        insert resgate;   

        Carta_de_Credito__c carta1 = TestUtils.criarCartaDeCredito(caso, 200);
        carta1.DocEntry_SAP__c = '123123';
        insert carta1;
        
        Resgate_de_Credito__c resgateCred = TestUtils.criarResgateDeCredito(resgate, carta1, conta, 200, false);
        resgateCred.RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL;
        insert resgateCred;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        
        Request_Parameters__c request = new Request_Parameters__c();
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

        request = new Request_Parameters__c ();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveRealizarOperacaoDeDowngradeNoSAPComSucesso() {
        Log log = new Log();
        SBQQ__Subscription__c assinaturaAtual;
        SBQQ__Subscription__c assinaturaDowngrade;
        SBQQ__QuoteLine__c quoteLineAtual;
        SBQQ__QuoteLine__c quoteLineDowngrade;
        Case casoDowngrade;

        Carta_de_Credito__c cartaCredito;
        List<Resgate_de_Credito__c> resgatesDeCredito;

        SBQQ__Quote__c quoteDowngrade = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c =: QuotePickListsValues.DOWNGRADE LIMIT 1];

        List<SBQQ__QuoteLine__c> quoteLines = new QuoteLineRepository().obterPorCotacao(new List<String> { quoteDowngrade.Id });

        for (SBQQ__QuoteLine__c qL : quoteLines) {
            if (qL.SBQQ__Number__c == 1) quoteLineDowngrade = qL;
            else if (qL.SBQQ__Number__c == 2) quoteLineAtual = qL;
        }

        cartaCredito = new CartaDeCreditoRepository().obterPorId([SELECT Id FROM Carta_de_Credito__c LIMIT 1][0].Id);
        resgatesDeCredito = new ResgateDeCreditoRepository().obterResgatesDeCreditoParaReconciliacao(cartaCredito.Id);
        assinaturaDowngrade = new SubscriptionRepository().obterPorCotacao(quoteDowngrade.Id);
        casoDowngrade = new CaseRepository().obterCasoRelacionadoPelaAssinaturaGerada(assinaturaDowngrade.Id);
        assinaturaAtual = new SubscriptionRepository().obterPorId(casoDowngrade.Assinatura__c);

        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinaturaAtual, casoDowngrade);
        Item_de_manutencao__c itemMulta = factoryItem.definirItemDeMulta(6, 600, 2);
        Item_de_manutencao__c itemValorPago = factoryItem.definirItemValoresPagos(500, 2, 7, 200);
        itemValorPago.CartaDeCredito__c = cartaCredito.Id;

        Item_de_manutencao__c itemDiariasReduzidas = factoryItem.definirItemDiariasReduzidas(200, 2, 2, 12);

        Item_de_manutencao__c itemAbatimento = factoryItem.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, 2, 100, 50);
        insert itemAbatimento;

        Item_de_manutencao__c descRetencao = factoryItem.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, 5, 200, 6, 40);
        descRetencao.DocEntry__c = '123123';
        insert descRetencao;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSAP = new StaticResourceCalloutMock();
        mockLoginSAP.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSAP);

        StaticResourceCalloutMock mockAssinaturaSAP = new StaticResourceCalloutMock();
        mockAssinaturaSAP.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockAssinaturaSAP);

        StaticResourceCalloutMock mockParcelaSAP = new StaticResourceCalloutMock();
        mockParcelaSAP.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcelaSAP);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        StaticResourceCalloutMock mockGetParcelaSAP = new StaticResourceCalloutMock();
        mockGetParcelaSAP.setStaticResource('GetParcelaoComParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices(123123)', mockGetParcelaSAP);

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

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + '585009' + '&sort_by=cycle&sort_order=desc&per_page=1', mockPeriodo);

<<<<<<< HEAD
=======
        StaticResourceCalloutMock mockGetPeriodosVindi = new StaticResourceCalloutMock();
        mockGetPeriodosVindi.setStaticResource('GetConsultaPeriodosVindi');
        mockGetPeriodosVindi.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A585009+AND+billing_at%3C%3D' + String.valueOf(System.today()) + '&sort_by=cycle&sort_order=desc&per_page=1', mockGetPeriodosVindi);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new DowngradeAssinaturaSAPUseCase(assinaturaAtual, assinaturaDowngrade, quoteLineAtual, 
                                            quoteLineDowngrade, itemMulta, itemValorPago, itemDiariasReduzidas, cartaCredito, 
                                            resgatesDeCredito, log).executar();
        Test.stopTest();

        System.assert(String.isNotEmpty(quoteLineDowngrade.DocEntry__c));
    }
}