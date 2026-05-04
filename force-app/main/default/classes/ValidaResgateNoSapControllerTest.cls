@isTest
private class ValidaResgateNoSapControllerTest {

    private class SAPCalloutMock implements HttpCalloutMock {
        private String mockBody;
        private Integer statusCode;

        public SAPCalloutMock(String mockBody, Integer statusCode) {
            this.mockBody = mockBody;
            this.statusCode = statusCode;
        }

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(this.mockBody);
            res.setStatusCode(this.statusCode);
            return res;
        }
    }

    @testSetup
    static void setup() {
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

        Request_Parameters__c paramsObter = new Request_Parameters__c();
        paramsObter.Name = 'ObterReconhecimentoDeUso';
        paramsObter.Named_Credential__c = 'SAP';
        paramsObter.Endpoint__c = '/SQLQueries(\'FINANCIAL_API_GET_USAGE_RECOGNITION_BY_REDEMPTION_NAME\')/List';
        paramsObter.Method__c = 'GET';
        paramsObter.Content_Type__c = 'application/json';
        paramsObter.TimeOut__c = 20000;
        insert paramsObter;
    }

    @isTest
    static void testValidaResgateNoSAPWithResults() {
        String jsonResponse = '{"value": [{"RedemptionName": "RGT-001", "CardCode": "C123", "MainUsage": 1, "RecognitionTaxDate": "2023-01-01", "OrderEntry": 1, "OrderStatus": "Open", "RecognitionEntry": 12, "RecognitionCode": 99}]}';
        montarMocksDeSucesso(jsonResponse, 'RGT-001');

        List<ValidaResgateNoSapController.FlowInput> inputs = new List<ValidaResgateNoSapController.FlowInput>();
        ValidaResgateNoSapController.FlowInput input = new ValidaResgateNoSapController.FlowInput();
        input.resgateName = 'RGT-001';
        inputs.add(input);

        Test.startTest();
        List<ValidaResgateNoSapController.RedemptionDTO> results = ValidaResgateNoSapController.validaResgateNoSAP(inputs);
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('RGT-001', results[0].RedemptionName);
        System.assertEquals('C123', results[0].CardCode);
        System.assertEquals(1, results[0].MainUsage);
        System.assertEquals('Open', results[0].OrderStatus);
    }

    @isTest
    static void testValidaResgateNoSAPEmpty() {
        String jsonResponse = '{"value": []}';
        montarMocksDeSucesso(jsonResponse, 'RGT-002');

        List<ValidaResgateNoSapController.FlowInput> inputs = new List<ValidaResgateNoSapController.FlowInput>();
        ValidaResgateNoSapController.FlowInput input = new ValidaResgateNoSapController.FlowInput();
        input.resgateName = 'RGT-002';
        inputs.add(input);

        Test.startTest();
        List<ValidaResgateNoSapController.RedemptionDTO> results = ValidaResgateNoSapController.validaResgateNoSAP(inputs);
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(null, results[0].RedemptionName); 
    }

    private static void montarMocksDeSucesso(String mockBodyObter, String resgateName) {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        SAPCalloutMock mockLogin = new SAPCalloutMock('{"SessionId": "test-token-123", "SessionTimeout": 30}', 200);
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        SAPCalloutMock mockObter = new SAPCalloutMock(mockBodyObter, 200);
        String endpoint = 'callout:SAP/SQLQueries(\'FINANCIAL_API_GET_USAGE_RECOGNITION_BY_REDEMPTION_NAME\')/List?redemptionName=\'' + resgateName + '\'';
        multiStaticMock.addRequestMock(endpoint, mockObter);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
