@isTest
public class CancelarAssinaturasAsyncUseCaseTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Id bookPadraoId = Test.getStandardPricebookId();

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        contratoFilho.Status = ContratoFilhoPickListsValues.CANCELADO;
        insert contratoFilho;

        Product2 produtoBasicoDuplo = TestUtils.criarProdutoBasicoDuplo();
        produtoBasicoDuplo.IdVindi__c = '160010';
        insert produtoBasicoDuplo;

        PricebookEntry pricebookEntryBasicoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoBasicoDuplo, 200);
        insert pricebookEntryBasicoDuplo;

        SBQQ__Quote__c cotacaoAtual = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        cotacaoAtual.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        cotacaoAtual.SBQQ__Type__c = QuotePickListsValues.ADESAO;
        insert cotacaoAtual;

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacaoAtual, produtoBasicoDuplo, pricebookEntryBasicoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.DocEntry__c = '123123';
        linhaCotacaoProdutoAtual.TransNum__c = '111222';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        linhaCotacaoProdutoAtual.SBQQ__Number__c = 3;
        insert linhaCotacaoProdutoAtual;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoBasicoDuplo, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.QuoteLineAnterior__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 7;
        assinaturaAtual.DiariasNaoUtilizadas__c = 1;
        assinaturaAtual.DiariasUtilizadas__c = 1;
        insert assinaturaAtual;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;

        Case caso = TestUtils.criarCaso(false, conta, contato, admAssunto);
        caso.RecordTypeId = CasoTipoDeRegistro.CANCELAMENTO_ASSINATURA;
        insert caso;

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.IdVindiFatura__c = null;
        insert resgate;    
        
        Carta_de_Credito__c carta1 = TestUtils.criarCartaDeCredito(caso, 200);
        insert carta1;

        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinaturaAtual, caso); 
        Item_de_manutencao__c itemValorPago = factory.definirItemValoresPagos(800, 1, 7, 200);
        itemValorPago.CartaDeCredito__c = carta1.Id;
        insert itemValorPago;

        Item_de_manutencao__c itemMulta = factory.definirItemDeMultaDeCancelamento(1000);
        itemMulta.DocEntry__c = '123123';
        itemMulta.TransNum__c = '222111';
        insert itemMulta;

        Item_de_manutencao__c itemDiariasUtilizadas = factory.definirItemDeDiariasUtilizadas(1, 200, 1, 12);
        insert itemDiariasUtilizadas;

        Item_de_manutencao__c itemDiariasNaoUtilizadas = factory.definirItemDeDiariasNaoUtilizadas(1, 200, 1, 12);
        insert itemDiariasNaoUtilizadas;

        Item_de_manutencao__c itemDebPendente = factory.definirItemDeMulta(2, 100, 3);
        itemDebPendente.IdVindi__c = '813381';
        itemDebPendente.DocEntry__c = '123123';
        insert itemDebPendente;

        Resgate_de_Credito__c resCredito = TestUtils.criarResgateDeCredito(resgate, carta1, conta, 200, false);
        resCredito.ItemDeManutencao__c = itemMulta.Id;
        insert resCredito;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request = new Request_Parameters__c();
        request.Name = 'CriaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'InativarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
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
        request.name = 'ConsultaPedidosVendaSap';
        request.Endpoint__c = '/Orders';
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
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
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
        request.Name = 'ConsultaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ObterAbsIdPorCodigoIbge';
        request.Endpoint__c = '/SQLQueries(\'sql02\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarNotaFiscalDeEntradaSAP';
        request.Endpoint__c = '/PurchaseInvoices';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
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

        insert requests;

        List<Empresa__c> configIds = new List<Empresa__c>();

        Empresa__c idproduto = new Empresa__c();
        idproduto.Name = 'ProdutoMultaCancelamentoIdVindi';
        idproduto.Valor__c = '123123';
        configIds.add(idproduto);

        idproduto = new Empresa__c();
        idproduto.Name = 'ProdutoDiariasUtilizadasIdVindi';
        idproduto.Valor__c = '456456';
        configIds.add(idproduto);

        idproduto = new Empresa__c();
        idproduto.Name = 'ProdutoCreditoValorPagoIdVindi';
        idproduto.Valor__c = '789789';
        configIds.add(idproduto);

        insert configIds;
    }

    @isTest
    public static void deveCancelarAssinaturaAsyncComSucessoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        mockServices(conta, assinatura);

        Set<Id> assinaturaIds = new Set<Id> { assinatura.Id };

        Test.startTest();
        new CancelarAssinaturasAsyncUseCase.CancelarAssinaturasAsync(assinaturaIds, caso.Id).executar();
        Test.stopTest();

        Case casoCancel = [SELECT Id, Id_Fatura_Vindi__c FROM Case LIMIT 1];

        System.assert(String.isNotEmpty(casoCancel.Id_Fatura_Vindi__c));
    }

    @isTest
    public static void deveCancelarAssinaturaAsyncComMotivoDeDesistencia7DiasTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        caso.Motivo_do_cancelamento__c = CasePickListsValues.DESISTENCIA_DENTRO_7_DIAS;
        update caso;

        mockServices(conta, assinatura);

        Set<Id> assinaturaIds = new Set<Id> { assinatura.Id };

        Test.startTest();
        new CancelarAssinaturasAsyncUseCase.CancelarAssinaturasAsync(assinaturaIds, caso.Id).executar();
        Test.stopTest();

        Case casoCancel = [SELECT Id, Id_Fatura_Vindi__c FROM Case LIMIT 1];

        System.assert(String.isNotEmpty(casoCancel.Id_Fatura_Vindi__c));
    }

    private static void mockServices(Account conta, SBQQ__Subscription__c assinatura) {        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockCriaFaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('PostBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockDeletaAssinaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857?cancel_bills=true', mockDeletaAssinaturaVindi);
        
        StaticResourceCalloutMock mockInativarProdutoAssinatura = new StaticResourceCalloutMock();
        mockInativarProdutoAssinatura.setStaticResource('PutProductItemResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/813381', mockInativarProdutoAssinatura);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapVazioResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+conta.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockCreditNotesSAP = new StaticResourceCalloutMock();
        mockCreditNotesSAP.setStatusCode(201);
        mockCreditNotesSAP.setStaticResource('CriarCartaDeCreditoSAPSucesso');
        multiStaticMock.addRequestMock('callout:SAP/CreditNotes', mockCreditNotesSAP);

        StaticResourceCalloutMock mockReconciliacaoSAP = new StaticResourceCalloutMock();
        mockReconciliacaoSAP.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacaoSAP);

        StaticResourceCalloutMock mockInvoice = new StaticResourceCalloutMock();
        mockInvoice.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockInvoice);

        StaticResourceCalloutMock mockGetParcelaSAP = new StaticResourceCalloutMock();
        mockGetParcelaSAP.setStaticResource('GetParcelaoComParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices(123123)', mockGetParcelaSAP);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);

        StaticResourceCalloutMock mockGetBP = new StaticResourceCalloutMock();
        mockGetBP.setStaticResource('NoResultQuerySAPResource');
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners?$filter=FederalTaxID+eq+\'472.751.010-33\'+and+CardType+eq+\'S\'+&$orderby=CreateDate+desc&$top=1', mockGetBP);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);

        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        StaticResourceCalloutMock mockNE = new StaticResourceCalloutMock();
        mockNE.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseInvoices', mockNE);

        String descricao = 'Desconto de arredondamento para equalização de valor mensal SAP x Vindi - ' + assinatura.Name;
        String descricaoEncoded = EncodingUtil.urlEncode(descricao, 'UTF-8');
        descricaoEncoded = descricaoEncoded.replace('+', '%20');
        String filtro = '?$filter=JournalRemarks+eq+\'' + descricaoEncoded + '\'+&$orderby=DocNum+desc&$top=1';

        StaticResourceCalloutMock mockGetIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockGetIncomingPaymentsSAP.setStaticResource('GetPedidosVendaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments'+filtro, mockGetIncomingPaymentsSAP);

        StaticResourceCalloutMock mockCancelIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockCancelIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        mockCancelIncomingPaymentsSAP.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments(229922)/CancelbyCurrentSystemDate', mockCancelIncomingPaymentsSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }
}