@isTest
public class CriarPedidoReservaSAPSchedulerTest {
	public static String CRON_EXP = '0 0 1 ? * FRI *';
    
    @testSetup 
    static void criarDados() {
        List<Empresa__c> configs = new List<Empresa__c>();
        Empresa__c config = new Empresa__c();
        config.Name = 'DiasParaConsultarCheckOutReserva';
        config.Valor__c = '2';
        configs.add(config);
        insert configs;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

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

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Resgate__c reserva = TestUtils.criarReserva(false, conta, caso, admHotelariaHotel);
        reserva.Status__c = ResgatePickListsValues.UTILIZADO;
        reserva.Valor__c = 1430;
        insert reserva;

        System.debug('Resgate::: ' + reserva);
        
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

        request = new Request_Parameters__c();
        request.Name = 'ConsultaPedidosVendaSap';
        request.Endpoint__c = '/Orders';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);
        insert requests;
    }
	
        @isTest
    static void criarPedidoAgendadoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        List<Resgate__c> resgates = new List<Resgate__c>();
        resgates.add(resgate);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        StaticResourceCalloutMock mockPedidoVendaGET = new StaticResourceCalloutMock();
        mockPedidoVendaGET.setStaticResource('GetPedidoVendaSAPResource2');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=U_Mon_Resgate+eq+\'' + resgate.Name + '\'+and+CardCode+eq+\'' + resgate.Conta__r.Id_SAP__c + '\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum&$orderby=CreationDate+desc&$top=1', mockPedidoVendaGET);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoCompraSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        StaticResourceCalloutMock mockPedidoCompraGET = new StaticResourceCalloutMock();
        mockPedidoCompraGET.setStaticResource('GetPedidoCompraSAPResource2');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders?$filter=U_Mon_Resgate+eq+\'' + resgate.Name + '\'+and+CardCode+eq+\'' + resgate.Administracao_Hotelaria__r.Name + '\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum&$orderby=CreationDate+desc&$top=1', mockPedidoCompraGET);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        String jobId = System.schedule('Criar Pedido da Reserva no SAP',CRON_EXP, new CriarPedidoReservaSAPScheduler());
        CriarPedidoReservaSAPScheduler cc = new CriarPedidoReservaSAPScheduler();
        Id jobidBatch= Database.executeBatch(cc);
        Test.stopTest();

        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        System.assertEquals(true, resgate.CriadoNoSAP__c);
        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assert(logs.size() != null);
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

}