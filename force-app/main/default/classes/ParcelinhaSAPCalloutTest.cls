@isTest
public class ParcelinhaSAPCalloutTest {
    
    @TestSetup
    static void makeData() {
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
        insert request;

        request = new Request_Parameters__c();
        request.name = 'ConsultarParcelinhasSAP';
        request.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        insert request;
    }

    @isTest
    public static void deveConsultarParcelinhasComSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        ParcelinhaSAPCallout callout = new ParcelinhaSAPCallout(log, token);
        ParcelinhaSAPCallout.ParcelinhaResponse response = callout.obterParcelinhas('123123');
        Test.stopTest();

        System.assert(response != null);
        System.assert(!response.value.isEmpty());
    }
}