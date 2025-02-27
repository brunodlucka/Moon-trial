@isTest 
public class PedidoSAPCalloutTest {

    @TestSetup 
    static void setup(){
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request = new Request_Parameters__c();
        request.name = 'ConsultaPedidosVendaSap';
        request.Endpoint__c = '/Orders';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultaPedidoCompraSap';
        request.Endpoint__c = '/PurchaseOrders';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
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
    static void consultarTest() {
        Log log = new Log();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetPedidosVendaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/OrdersSFdev000173', mock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        PedidoSAPCallout.PedidoResponse response = new PedidoSAPCallout(log).consultar('SFdev000173');
        Test.stopTest();

        System.assertEquals('SFdev000173', response.Value[0].CardCode);
        System.assertEquals('bost_Open', response.Value[0].DocumentStatus);
    }

    @isTest 
    static void consultarPedidoVendaComDocEntryTest() {
        Log log = new Log();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetPedidoVendaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders(229922)', mock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
            PedidoSAPCallout.Pedido response = new PedidoSAPCallout(log).consultarPedidoVendaComDocEntry('229922');
        Test.stopTest();

        System.assertEquals('229922', response.DocEntry);
    }

    @isTest 
    static void consultarPedidoCompraComDocEntryTest() {
        Log log = new Log();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetPedidoCompraSapResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders(229922)', mock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
            PedidoSAPCallout.Pedido response = new PedidoSAPCallout(log).consultarPedidoCompraComDocEntry('229922');
        Test.stopTest();

        System.assertEquals('229922', response.DocEntry);
    }

    @isTest 
    static void cancelarPedidosTeste() {
        Log log = new Log();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockPC = new StaticResourceCalloutMock();
        mockPC.setStaticResource('GetPedidoCompraSapResource');
        mockPC.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders(229922)/Cancel', mockPC);

        StaticResourceCalloutMock mockPV = new StaticResourceCalloutMock();
        mockPV.setStaticResource('GetPedidoCompraSapResource');
        mockPV.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/Orders(229922)/Cancel', mockPV);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
            Boolean cancelouPC = new PedidoSAPCallout(log).cancelarPedidoCompra('229922');
            Boolean cancelouPV = new PedidoSAPCallout(log).cancelarPedidoVenda('229922');
        Test.stopTest();

        System.assert(cancelouPC);
        System.assert(cancelouPV);
    }

    @isTest 
    static void consultarComFiltroTest() {
        Log log = new Log();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetPedidosVendaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?SFdev000173', mock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        PedidoSAPCallout.PedidoResponse response = new PedidoSAPCallout(log).consultar('SFdev000173', '/Orders?');
        Test.stopTest();

        System.assertEquals('SFdev000173', response.Value[0].CardCode);
    }

    @isTest 
    static void consultarPedidosDeClienteSemPedidoAbertoTest() {
        Log log = new Log();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetPedidosVendaSapVazioResource');
        multiStaticMock.addRequestMock('callout:SAP/OrdersSFdev000173', mock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        PedidoSAPCallout.PedidoResponse response = new PedidoSAPCallout(log).consultar('SFdev000173');
        Test.stopTest();

        System.assert(response.Value.isEmpty());
        System.assertEquals(false, response.clienteTemPedidoAberto());
    }

    @isTest
    static void criarPedidoVendaTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.DocDueDate = '2022-03-23';
        pedido.DocDate = '2022-03-23';
        pedido.NumAtCard = 'Conversão de diárias da Assinatura Nº0000592';
        pedido.BPL_IDAssignedToInvoice = '1';
        pedido.DocType = 'I';
        pedido.ControlAccount = '112010008';
        pedido.CardCode = 'SFdev-000242';
        pedido.SequenceSerial = '00000499';

        PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
        item.ItemCode = '000401';
        item.Quantity = 9.0;
        item.UnitPrice = 708.21;
        item.LineTotal = 708.21;
        item.U_ConvertionId = '167';
        item.U_Category = 'Básico Duplo';
        item.U_TypeId = '1';
        item.Usage = '16';
        item.CostingCode = '11212200';
        item.AgreementNo = '621126';
        item.AgreementRowNumber = '1';

        pedido.DocumentLines = new List<PedidoSAPCallout.ItemPedido>{item};

        Test.startTest();
        pedido = new PedidoSAPCallout(new Log()).criarPedidoVenda(pedido);
        Test.stopTest();

        System.assertEquals('229984', pedido.DocEntry);
        System.assertEquals(true, pedido.pedidoCriado());
    }

    @isTest
    static void criarPedidoCompraTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoCompraSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
        pedido.DocDueDate = '2022-03-23';
        pedido.DocDate = '2022-03-23';
        pedido.NumAtCard = 'Conversão de diárias da Assinatura Nº0000592';
        pedido.BPL_IDAssignedToInvoice = '1';
        pedido.DocType = 'I';
        pedido.ControlAccount = '112010008';
        pedido.CardCode = 'C0001315';

        PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
        item.ItemCode = '000401';
        item.Quantity = 9.0;
        item.UnitPrice = 708.21;
        item.LineTotal = 708.21;
        item.U_ConvertionId = '167';
        item.U_Category = 'Básico Duplo';
        item.U_TypeId = '1';
        item.Usage = '40';
        item.CostingCode = '11212200';
        item.FreeText = 'Conversão';

        pedido.DocumentLines = new List<PedidoSAPCallout.ItemPedido>{item};
        PedidoSAPCallout.Tax taxExtension = new PedidoSAPCallout.Tax();
        taxExtension.MainUsage = '39';
        pedido.TaxExtension = taxExtension;

        Test.startTest();
        pedido = new PedidoSAPCallout(new Log()).criarPedidoCompra(pedido);
        Test.stopTest();

        System.assertEquals('137374', pedido.DocEntry);
        System.assertEquals(true, pedido.pedidoCriado());
    }
}