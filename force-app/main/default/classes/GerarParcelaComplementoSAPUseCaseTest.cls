@isTest
public class GerarParcelaComplementoSAPUseCaseTest {

    @TestSetup
    static void makeData() {

        Account conta = TestUtils.criarConta(true);

        Resgate__c resgate = new Resgate__c();
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        resgate.ValorComplemento__c = 100;
        resgate.ValorComplementoSemMargem__c = 100;
        resgate.QuantidadeParcelasComplemento__c = 2;
        resgate.Check_out__c = Datetime.now();
        resgate.Conta__c = conta.Id;
        insert resgate;

        Product2 produtoComplemento = TestUtils.criarProdutoComplemento();
        insert produtoComplemento;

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
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveGerarInvoiceDeComplementoNoSAPComSucessoTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        StaticResourceCalloutMock mockPeriodo = new StaticResourceCalloutMock();
        mockPeriodo.setStaticResource('GetConsultaPeriodosVindi');
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=566857&sort_by=cycle&sort_order=desc', mockPeriodo);

        StaticResourceCalloutMock mockPeriodo2 = new StaticResourceCalloutMock();
        mockPeriodo2.setStaticResource('GetConsultaPeriodosVindi');
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=566857&sort_by=cycle&sort_order=desc&per_page=1', mockPeriodo2);

        StaticResourceCalloutMock mockPeriodo3 = new StaticResourceCalloutMock();
        mockPeriodo3.setStaticResource('GetConsultaPeriodosVindi');
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A566857+AND+billing_at%3C%3D2026-03-06&sort_by=cycle&sort_order=desc&per_page=1', mockPeriodo3);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new GerarParcelaComplementoSAPUseCase.GerarParcelaComplementoSAP(reserva.Id).executar();
        Test.stopTest();

        reserva = [SELECT Id, DocEntryParcelaoComplemento__c FROM Resgate__c LIMIT 1];

        System.assertNotEquals(null, reserva.DocEntryParcelaoComplemento__c);
    }
}