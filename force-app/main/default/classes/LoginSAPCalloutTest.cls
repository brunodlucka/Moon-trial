@isTest
public class LoginSAPCalloutTest {

    @TestSetup
    static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        insert request;
    }

    @istest static void efetuarLoginNoSAPTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('LoginSapSucesso');
        Test.setMock(HttpCalloutMock.class, mock);

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        Test.startTest();
        
        String sessionId = token.obter();
        token.salvarLogs();
        Test.stopTest();
        
        System.assertEquals('B1SESSION=a201028a-3b10-11ec-8000-005056b5bd78; CompanyDB=SBOMONTREAL; ROUTEID=.node4', sessionId);		
        List<Log__c> logs = [SELECT ID FROM Log__c ];
        System.assertEquals(1, logs.size());
    }

    @istest static void efetuarLoginNoSAPTest_Fail() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('LoginSapFailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        Test.startTest();
        String sessionId = token.obter();
        token.salvarLogs();
        Test.stopTest();

        System.assertEquals('B1SESSION=null; CompanyDB=SBOMONTREAL; ROUTEID=.node4', sessionId);
        List<Log__c> logs = [SELECT ID FROM Log__c ];
        System.assertEquals(1, logs.size());
    }
}