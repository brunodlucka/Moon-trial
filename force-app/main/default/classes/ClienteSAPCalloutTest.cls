/**
 * @Author: Bruno Pereira
 * @Descrição: Integração com o SAP para utilização dos dados.
 * @Data: 29/10/2021
 */

@isTest
public class ClienteSAPCalloutTest {

    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'CriaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'AtualizaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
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

        insert requests;
    }

    @isTest static void cadastrarClienteSapSucesso(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        String formaPagamento = 'Débito em Conta';
        String banco = 'itau';
        callout.cadastrar(acc, formaPagamento, banco);
        Test.stopTest();

        System.assert(callout.responseSucesso());
    }
    

    @isTest static void cadastrarClienteSapFalha(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();

        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapFalhaResource');
        mockCadastro.setStatusCode(400);
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        String formaPagamento = 'Débito em Conta';
        String banco = 'itau';
        callout.cadastrar(acc, formaPagamento, banco);
        Test.stopTest();

        System.assert(!callout.responseSucesso());
    }

    @isTest 
    static void atualizaClienteSapSomenteConta(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('LoginSapSucesso');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        callout.atualizar(acc);
        callout.salvarLogs();
        Test.stopTest();

        List<Log__c> logs = [Select Id From Log__c];

        System.assertEquals(2, logs.size());
    }

    @isTest 
    static void atualizaClienteSapComContaFormaPagamentoEBanco(){
        Log log = new Log();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        ClienteSAPCallout callout = new ClienteSAPCallout(log);

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('LoginSapSucesso');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        String formaPagamento = 'Débito em Conta';
        String banco = 'itau';
        callout.atualizar(acc,formaPagamento,banco);
        callout.salvarLogs();
        Test.stopTest();

        List<Log__c> logs = [Select Id From Log__c];

        System.assertEquals(2, logs.size());
    }
}