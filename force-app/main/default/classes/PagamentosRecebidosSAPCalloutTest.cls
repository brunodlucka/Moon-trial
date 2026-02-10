@isTest
public class PagamentosRecebidosSAPCalloutTest {

    @TestSetup
    static void setup(){
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();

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
        request.Name = 'CriarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments	';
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

        insert requests;
    }


    @isTest
    static void criarDescontoRetencaoTest() {
        Log log = new Log();
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        PagamentosRecebidosSAPCallout descontoSAPCallout  = new PagamentosRecebidosSAPCallout(log);

        PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
        desconto.CardCode = 'SFdev-001068';
        desconto.BPLID = 1;
        desconto.DocType = 'C';
        desconto.DocDate = String.valueOf(Date.today());
        desconto.DueDate = String.valueOf(Date.today());
        desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
        desconto.CashAccount = '441010002';
        desconto.CashSum = 220.36;
        desconto.JournalRemarks = 'Desconto de retenção na assinatura X';

        PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
        paymentInvoices.DocEntry = '5017153';
        paymentInvoices.InvoiceType = 'it_Invoice';
        paymentInvoices.SumApplied = 220.36;
        paymentInvoices.InstallmentId = 1;
        paymentInvoices.DistributionRule = '11212200';

        desconto.paymentInvoices = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>{paymentInvoices};

        Test.startTest();
        PagamentosRecebidosSAPCallout.Desconto descontoCriado = descontoSAPCallout.registrarPagamentoRecebido(desconto);
        Test.stopTest();


        System.assertEquals('SFdev-000732', descontoCriado.CardCode);
        System.assertEquals(true, descontoCriado.pedidoCriado());
    }

    @isTest
    public static void deveConsultarPagamentosRecebidosTest() {
        PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout  = new PagamentosRecebidosSAPCallout(new Log());

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments(123123)', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        PagamentosRecebidosSAPCallout.Desconto response = pagamentosRecebidosSAPCallout.obterPagamentoRecebido('123123'); 
        Test.stopTest();

        System.assertNotEquals(null, response);
    }

    @isTest
    public static void obterDescontoDeArredondamentoTest() {
        PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout  = new PagamentosRecebidosSAPCallout(new Log());

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostDescontoRetencaoSAPResourceDescontoListResponse');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments?$filter=U_MON_IdFatura+eq+\'ARDT-%7B123123%7D\'+&$orderby=DocNum+desc&$top=1', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        PagamentosRecebidosSAPCallout.DescontoListResponse response = pagamentosRecebidosSAPCallout.obterDescontoDeArredondamento('123123');
        Test.stopTest();

        System.assertNotEquals(null, response.value);
    }

    @isTest
    public static void deveCancelarPagamentosRecebidosTest() {
        PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout  = new PagamentosRecebidosSAPCallout(new Log());

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostDescontoRetencaoSAPResource');
        mockParcela.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments(123123)/CancelbyCurrentSystemDate', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        Integer statusCodeResposta = pagamentosRecebidosSAPCallout.cancelarPagamentoRecebido('123123'); 
        Test.stopTest();

        System.assert(statusCodeResposta == 200);
    }
}