@isTest
public class GerarPedidoReservaSAPUseCaseTest {

    @TestSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 produtoComplemento = TestUtils.criarProdutoComplemento();
        insert produtoComplemento;
        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        completo.Valor_Maximo__c = 271.26;
        Product2 produtoConversao = TestUtils.criarProdutoTaxaDeConversao();
        List<Product2> listaProdutos = new List<Product2>{basico, completo, produtoConversao};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, completo, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 10);
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linhaBasico, linhaCompleto};
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);
        contratoFilho.ID_Assinatura_SAP__c = '622324';
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico};
        insert assinaturas;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(false, admHotelariaCidade);
        admHotelariaHotel.Pendente_sincronizacao_SAP__c = true;
        insert admHotelariaHotel;

        Resgate__c reserva;
        try {
            reserva = TestUtils.criarReserva(false, conta, caso, admHotelariaHotel);
            reserva.Status__c = ResgatePickListsValues.UTILIZADO;
            reserva.CancelamentoComMulta__c = false;
            reserva.Valor__c = 1430;
            insert reserva;
        } catch (Exception ex) {
            System.debug(ex.getMessage());
            System.debug(ex.getStackTraceString());
        }

        
        List<Asset> ativos = criarAtivos(reserva, conta, assBasico);
        insert ativos;

        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, reserva);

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
        request.Name = 'CriarPedidoVendaSAP';
        request.Endpoint__c = '/Orders';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request); 

        request = new Request_Parameters__c();
        request.Name = 'CriarPedidoCompraSAP';
        request.Endpoint__c = '/PurchaseOrders';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);
        insert requests;
    }

    @isTest
    public static void resgateConcluidoDeveGerarPedidosDeCompraEVendaCorretamenteNoSapTest() {
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        resgate.ValorComplemento__c = 100;
        resgate.ValorComplementoSemMargem__c = 100;
        resgate.QuantidadeParcelasComplemento__c = 1;
        update resgate;

        montarMocksDeSucesso(false, resgate);

        Test.startTest();
        new GerarPedidoReservaSAPUseCase(new List<Resgate__c> { resgate }).executar();
        Test.stopTest();

        System.debug('EXCEPTION ========> ');
        System.debug([SELECT Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1]);

        resgate = TestUtils.obterPrimeiraReservaEncontrada();
        System.assertEquals(true, resgate.CriadoNoSAP__c);
    }

    @isTest
    public static void resgateConcluidoDeveRecuperarPedidosDeCompraEVendaCorretamenteNoSapTest() {
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        resgate.ValorComplemento__c = 100;
        resgate.ValorComplementoSemMargem__c = 100;
        resgate.QuantidadeParcelasComplemento__c = 1;
        update resgate;

        montarMocksDeSucesso(true, resgate);

        Test.startTest();
        new GerarPedidoReservaSAPUseCase(new List<Resgate__c> { resgate }).executar();
        Test.stopTest();

        resgate = TestUtils.obterPrimeiraReservaEncontrada();
        System.assertEquals(true, resgate.CriadoNoSAP__c);
    }

    @isTest
    public static void resgateConcluidoDeveGerarPedidosDeCompraEVendaCorretamenteNoSapNoShowTest() {
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        resgate.ValorComplemento__c = 100;
        resgate.ValorComplementoSemMargem__c = 100;
        resgate.QuantidadeParcelasComplemento__c = 1;
        update resgate;

        montarMocksDeSucesso(false, resgate);

        Test.startTest();
        new GerarPedidoReservaSAPUseCase(new List<Resgate__c> { resgate }, true, 50, 150, 100, null).executar();
        Test.stopTest();

        resgate = TestUtils.obterPrimeiraReservaEncontrada();
        System.assertEquals(true, resgate.CriadoNoSAP__c);
    }
    
    public static List<Asset> criarAtivos(Resgate__c resgate, Account conta, SBQQ__Subscription__c assinatura) {
        List<Asset> ativos = new List<Asset>();
        for(Integer i=0; i<10; i++) {
            Asset ativo = criarAtivo(resgate, conta, assinatura);
            ativos.add(ativo);
        }

        return ativos;
    }

    public static Asset criarAtivo(Resgate__c resgate, Account conta, SBQQ__Subscription__c assinatura) {
        Asset ativo = new Asset();
        ativo.Name = 'Diária Qualquer';
        ativo.AccountId = conta.Id;
        ativo.Status = AssetPickListsValues.UTILIZADO;
        ativo.Resgate__c = resgate.Id;
        ativo.Data_de_Utilizacao__c = Date.today().addDays(-10);
        ativo.SBQQ__CurrentSubscription__c = assinatura.Id;

        return ativo;
    }

    private static void montarMocksDeSucesso(Boolean pedidoJaExistente, Resgate__c resgate) {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoCompraSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        StaticResourceCalloutMock mockGetPV = new StaticResourceCalloutMock();
        StaticResourceCalloutMock mockGetPC = new StaticResourceCalloutMock();

        if (pedidoJaExistente) {
            mockGetPV.setStaticResource('GetPedidosVendaSapResource');
            mockGetPC.setStaticResource('GetPedidosVendaSapResource');
        } else {
            mockGetPV.setStaticResource('NoResultQuerySAPResource');
            mockGetPC.setStaticResource('NoResultQuerySAPResource');
        }

        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=U_Mon_Resgate+eq+\''+resgate.Name+'\'+and+CardCode+eq+\''+resgate.Conta__r.Id_SAP__c+'\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum&$orderby=CreationDate+desc&$top=1', mockGetPV); 
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders?$filter=U_Mon_Resgate+eq+\''+resgate.Name+'\'+and+CardCode+eq+\''+resgate.Administracao_Hotelaria__r.CardCodeSAPFormula__c+'\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum&$orderby=CreationDate+desc&$top=1', mockGetPC);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }
}