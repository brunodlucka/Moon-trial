/**
 * @Author: Bruno Pereira
 * @Descrição: Classe de Teste
 * @Data: 05/10/2021
 */

@isTest
public class ItensAssinaturaSAPCalloutTest {
    @testSetup static void criarDadosTeste() {
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ConsultaItensAssinaturaSAP';
        request.Endpoint__c = '/items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        insert request;

        Request_Parameters__c request2 = new Request_Parameters__c ();
        request2.Name = 'LoginSAP';
        request2.Endpoint__c = '/Login';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'SAP';
        request2.UserName_Login_SAP__c = 'Jarvis';
        request2.Company_DB_Login_SAP__c = 'SBOMONTREAL';
        request2.Password_Login_SAP__c = 'J@rv15@GM';
        insert request2;
    }

    @isTest
    static void consultarProductItemsComSucesso() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetSAPProductItemsResourceSucess');
        Test.setMock(HttpCalloutMock.class, mock);

        Log log = new Log();
        ItensAssinaturaSAPCallout.ProductItemsResponse productsResponse = new ItensAssinaturaSAPCallout.ProductItemsResponse();
        Test.startTest();
        productsResponse = new ItensAssinaturaSAPCallout(log).consultarTodosProductItemsDoSAP();
        new ItensAssinaturaSAPCallout(log).salvarLogs();
        Test.stopTest();

        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assert(productsResponse.value != null);
        System.assertEquals(productsResponse.value[0].ItemCode, '000439');
        System.assertEquals(productsResponse.value[0].ItemName, 'Reserva de Diarias - Ideal Triplo');
        System.assertEquals(productsResponse.value[0].Properties1, 'tYES');
        System.assert(logs.size()>0);
    }

    @isTest
    static void consultarProductItems_FAIL() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetSAPProductItemsResourceFail');
        Test.setMock(HttpCalloutMock.class, mock);

        Log log = new Log();
        ItensAssinaturaSAPCallout.ProductItemsResponse productsResponse = new ItensAssinaturaSAPCallout.ProductItemsResponse();
        Test.startTest();
        productsResponse = new ItensAssinaturaSAPCallout(log).consultarTodosProductItemsDoSAP();
        Test.stopTest();

        System.assertEquals(-1000, productsResponse.error.code);
        System.assertEquals('Property \'Propertiesr\' of \'Item\'is invalid', productsResponse.error.message.value);
        System.assertEquals('en-us', productsResponse.error.message.lang);
    }
}