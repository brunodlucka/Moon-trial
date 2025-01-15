@isTest
public class GerarPedidosRessarcimentoSAPUseCaseTest {
    
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESSARCIMENTO;
        resgate.Valor__c = 377;
        insert resgate;
        
        Item_de_resgate__c itemDeResgate = TestUtils.criarItemDeResgate(true, resgate);
        
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        produto.Valor_Maximo__c = 377.70;
        insert produto;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        List<Asset> ativos = TestUtils.criarListaDeAtivos(true, 5, conta, produto, assinatura);

        for (Asset ativo : ativos) {
            ativo.Resgate__c = resgate.Id;
            ativo.Status = AssetPickListsValues.CONVERTIDO;
            ativo.Valor_de_resgate__c = 377;
        }

        update ativos;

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

        insert requests;
    }

    @isTest
    public static void deveRealizarExecucaoDoQueueableTest() {
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        List<Resgate__c> resgates = new List<Resgate__c> { resgate };

        mockServices(resgate);

        Resgate__c resgateOld = TestUtils.obterPrimeiroResgateEncontrado();
        Map<Id, Resgate__c> oldRecordMap = new Map<Id, Resgate__c>();
        oldRecordMap.put(resgateOld.Id, resgateOld);   

        Test.startTest();
        GerarPedidosRessarcimentoSAPUseCase useCase = new GerarPedidosRessarcimentoSAPUseCase(resgates, oldRecordMap);
        useCase.executar();
        Test.stopTest();

        System.assert(!resgates.isEmpty());
    }

    @isTest
    public static void deveGerarPedidoDeVendaECompraDoResgateDeRessarcimentoPelaUseCaseTest() {

        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;

        mockServices(resgate);

        List<Resgate__c> resgates = new List<Resgate__c> { resgate };

        Resgate__c resgateOld = TestUtils.obterPrimeiroResgateEncontrado();
        Map<Id, Resgate__c> oldRecordMap = new Map<Id, Resgate__c>();
        oldRecordMap.put(resgateOld.Id, resgateOld);        

        Test.startTest();
        GerarPedidosRessarcimentoSAPUseCase.GerarPedidosRessarcimentoSAP useCase = new GerarPedidosRessarcimentoSAPUseCase.GerarPedidosRessarcimentoSAP(resgate.Id);
        useCase.executar();
        Test.stopTest();

        List<Asset> ativosAtualizados = [SELECT Id, DocEntry__c FROM Asset];
        Resgate__c resgateAtualizado = TestUtils.obterPrimeiroResgateEncontrado();

        for (Asset ativo : ativosAtualizados) {
            Assert.isNotNull(ativo.DocEntry__c, 'O DocEntry de PV deve estar preenchido');
        }

        Assert.isTrue(resgateAtualizado.CriadoNoSAP__c, 'O flag CriadoNoSAP deve estar marcado');
    }

    private static void mockServices(Resgate__c resgate) {

        String cardCodePC = resgate.Conta__r.IdSAPFornecedor__c;
        String cardCodePV = resgate.Conta__r.Id_SAP_txt__c ?? resgate.Conta__r.Id_SAP__c;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoCompraSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        StaticResourceCalloutMock mockGetPV = new StaticResourceCalloutMock();
        StaticResourceCalloutMock mockGetPC = new StaticResourceCalloutMock();
        StaticResourceCalloutMock mockGetFornecedor = new StaticResourceCalloutMock();

        mockGetPV.setStaticResource('NoResultQuerySAPResource');
        mockGetPC.setStaticResource('NoResultQuerySAPResource');
        mockGetFornecedor.setStaticResource('NoResultQuerySAPResource');
        
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=U_Mon_Resgate+eq+\''+resgate.Name+'\'+and+CardCode+eq+\''+cardCodePV+'\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum&$orderby=CreationDate+desc&$top=1', mockGetPV);

        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders?$filter=U_Mon_Resgate+eq+\''+resgate.Name+'\'+and+CardCode+eq+\''+cardCodePC+'\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum&$orderby=CreationDate+desc&$top=1', mockGetPC);

        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners?$filter=FederalTaxID+eq+\'472.751.010-33\'+and+CardType+eq+\'S\'+&$orderby=CreateDate+desc&$top=1', mockGetPC);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);

        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }
}