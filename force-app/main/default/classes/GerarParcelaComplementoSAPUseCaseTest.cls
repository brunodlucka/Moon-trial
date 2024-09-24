@isTest
public class GerarParcelaComplementoSAPUseCaseTest {

    @TestSetup
    static void makeData() {
        Resgate__c resgate = new Resgate__c();
        resgate.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        resgate.ValorComplemento__c = 100;
        resgate.ValorComplementoSemMargem__c = 100;
        resgate.QuantidadeParcelasComplemento__c = 2;
        resgate.Check_out__c = Datetime.now();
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

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new GerarParcelaComplementoSAPUseCase.GerarParcelaComplementoSAP(reserva.Id).executar();
        Test.stopTest();

        reserva = [SELECT Id, DocEntryParcelaoComplemento__c FROM Resgate__c LIMIT 1];

        System.assertNotEquals(null, reserva.DocEntryParcelaoComplemento__c);
    }
}