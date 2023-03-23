@isTest
public class AtualizarDadosClienteUseCaseTest {
    @testSetup static void criarDados() {
        Request_Parameters__c request3 = new Request_Parameters__c ();
        request3.Name = 'AtualizaClienteVindi';
        request3.Endpoint__c = '/customers';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'PUT';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';
        insert request3;

        Request_Parameters__c request4 = new Request_Parameters__c ();
        request4.Name = 'LoginSAP';
        request4.Endpoint__c = '/Login';
        request4.Content_Type__c = 'application/json';
        request4.Method__c = 'POST';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'SAP';
        request4.UserName_Login_SAP__c = 'Jarvis';
        request4.Password_Login_SAP__c = 'J@rv15@GM';
        request4.Company_DB_Login_SAP__c = 'SBOMONTREAL';
        insert request4;

        Request_Parameters__c request5 = new Request_Parameters__c ();
        request5.Name = 'AtualizaClienteSAP';
        request5.Endpoint__c = '/BusinessPartners';
        request5.Content_Type__c = 'Application/json';
        request5.Method__c = 'PATCH';
        request5.TimeOut__c = 20000;
        request5.Named_Credential__c = 'SAP';
        insert request5;

        Account conta = TestUtils.criarConta(false);
        conta.Name = 'Teste';
        conta.email__c = 'bruno@teste.com';
        conta.Phone = '1154430348';
        conta.Extensao__c = '674643';
        conta.Celular__c = '11990029002';
        conta.Id_Vindi__c = '12323';
        insert conta;

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Conta_Trigger__c = true;
        insert checkBoxTrigger;
    }

    @isTest static void atualizarContaSucesso() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
        conta.Name = 'Bruno Pereira';
        conta.Cliente_Inserido_no_SAP__c = true;

        Test.startTest();
        update conta;
        Test.stopTest();

        Account contaNome = [SELECT ID, name FROM Account LIMIT 1];
        System.assertEquals('Bruno Pereira', contaNome.Name);
    }

     @isTest static void atualizarContaSucessoSemChamarIntegracao() {

        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
        conta.Limite_de_Credito__c = 100.00;

        Test.startTest();
		update conta;
        Test.stopTest();

        Account contaNome = [SELECT ID, name FROM Account LIMIT 1];
        System.assertEquals(100.00, conta.Limite_de_Credito__c);

        List<Log__c> listaLogs = [SELECT ID FROM Log__c];
        System.assertEquals(0, listaLogs.size());
    }

}