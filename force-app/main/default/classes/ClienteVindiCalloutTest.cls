@isTest
global class ClienteVindiCalloutTest {

    @testSetup static void criarDadosTesteConsulta() {
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ConsultaClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Request_Parameters__c request2 = new Request_Parameters__c ();
        request2.Name = 'CriaClienteVindi';
        request2.Endpoint__c = '/customers';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        insert request2;

        Request_Parameters__c request3 = new Request_Parameters__c ();
        request3.Name = 'AtualizaClienteVindi';
        request3.Endpoint__c = '/customers';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'PUT';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';
        insert request3;

        Request_Parameters__c request4 = new Request_Parameters__c ();
        request4.Name = 'DeletarClienteVindi';
        request4.Endpoint__c = '/customers';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'DELETE';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';
        insert request4;

        Account conta = TestUtils.criarConta(false);
        conta.Name = 'Teste';
        conta.email__c = 'bruno@teste.com';
        conta.Phone = '1154430348';
        conta.Extensao__c = '674643';
        conta.Celular__c = '11990029002';
        insert conta;
    }

    @isTest static void consultarNaVindi_ClientePorCpf() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        ClienteVindiCallout clienteCallout = new ClienteVindiCallout();
        ClienteVindiCallout.CustomerResponse response = clienteCallout.consultarPorCpf('40048847054');
        Test.stopTest();
        ClienteVindiCallout.Customer customer = response.obterPrimeiroCliente();
        System.assertEquals('Gelsomino Danzo', String.valueOf(customer.name));
        System.assertEquals('1000001', customer.id);
        System.assertEquals('Rua Walt Disney', customer.address.street);
        System.assertEquals(2, customer.phones.size());
        System.assertEquals('11990029002', customer.phones[0].number_z);
    }

    @isTest static void consultarNaVindi_ClientePorCpf_Fail() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CustomerResourceBadRequest');
        Test.setMock(HttpCalloutMock.class, mock);
        mock.setStatusCode(400);

        Test.startTest();
        ClienteVindiCallout cliente = new ClienteVindiCallout();
        ClienteVindiCallout.CustomerResponse response = cliente.consultarPorCpf('40048847054');
        Test.stopTest();

        System.assertEquals(1, response.errors.size());
    }

    @isTest static void consultarNaVindi_ClientePorCpf_InternalServerError () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CustomerResourceBadRequest');
        Test.setMock(HttpCalloutMock.class, mock);
        mock.setStatusCode(500);

        try{
            ClienteVindiCallout cliente = new ClienteVindiCallout();
            ClienteVindiCallout.CustomerResponse response = cliente.consultarPorCpf('40048847054');
            System.assert(false, 'Não deveria chegar aqui');
        }catch(Exception ex){
            System.assert(true);
        }
    }

    @isTest static void cadastrarNaVindi() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
		
        ClienteVindiCallOut.Customer cliente = new ClienteVindiCallOut.Customer();
        cliente.converterDa(conta);
        
        Test.startTest();
        ClienteVindiCallout clienteCallout = new ClienteVindiCallout();
        ClienteVindiCallout.CustomerResponse response = clienteCallout.cadastrar(cliente);
        Test.stopTest();
		
        
        System.assertEquals('Manoel Sola de Sa Pato', response.customer.name);
        System.assertEquals('1133002', response.customer.id);
        System.assertEquals('R. do Paraiso', response.customer.address.street);
        System.assertEquals('286187', response.customer.phones[0].id);
        System.assertEquals('11990029002', response.customer.phones[0].number_z);
    }

    @isTest static void cadastrarNaVindi_Fail() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CustomerResourceBadRequest');
        Test.setMock(HttpCalloutMock.class, mock);
        mock.setStatusCode(400);

        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
        
        ClienteVindiCallOut.Customer cliente = new ClienteVindiCallOut.Customer();
        cliente.converterDa(conta);

        Test.startTest();
        ClienteVindiCallout.CustomerResponse response = new ClienteVindiCallout().cadastrar(cliente);
        System.assertEquals(1, response.errors.size());
        Test.stopTest();
    }

    @isTest static void atualizarNaVindi(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
        
        ClienteVindiCallOut.Customer cliente = new ClienteVindiCallOut.Customer();
        cliente.converterDa(conta);

        Test.startTest();
        ClienteVindiCallout.CustomerResponse response = new ClienteVindiCallout().atualizar(cliente);
        Test.stopTest();

        System.assertEquals('Teodoro Eclesiastico Petronio', response.customer.name);
        System.assertEquals('1133263', response.customer.id);
        System.assertEquals('Rua Padre Cicero Romao Batista', response.customer.address.street);
        System.assertEquals('286187', response.customer.phones[0].id);
        System.assertEquals('mobile', response.customer.phones[0].phone_type);
        System.assertEquals('286188', response.customer.phones[1].id);
        System.assertEquals('landline', response.customer.phones[1].phone_type);
        System.assertEquals('1190039002', response.customer.phones[1].number_z);
    }

    @isTest static void atualizarNaVindi_Fail(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CustomerResourceBadRequest');
        mock.setStatusCode(400);
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
        
        ClienteVindiCallOut.Customer cliente = new ClienteVindiCallOut.Customer();
        cliente.converterDa(conta);

        Test.startTest();
        ClienteVindiCallout.CustomerResponse response = new ClienteVindiCallout().atualizar(cliente);
        System.assertEquals(1, response.errors.size());
        Test.stopTest();

    }

    @isTest static void deletarNaVindi(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutCustomerResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
        conta.Id_Vindi__c = '12345';
        update conta;

        Test.startTest();
        ClienteVindiCallout.CustomerResponse response = new ClienteVindiCallout().deletar(conta);
        Test.stopTest();

        System.assertEquals('Teodoro Eclesiastico Petronio', response.customer.name);
        System.assertEquals('1133263', response.customer.id);
        System.assertEquals('Rua Padre Cicero Romao Batista', response.customer.address.street);
        System.assertEquals('286187', response.customer.phones[0].id);
        System.assertEquals('mobile', response.customer.phones[0].phone_type);
        System.assertEquals('286188', response.customer.phones[1].id);
        System.assertEquals('landline', response.customer.phones[1].phone_type);
        System.assertEquals('1190039002', response.customer.phones[1].number_z);
        
    }

    @isTest static void deletarNaVindi_Fail(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CustomerResourceBadRequest');
        mock.setStatusCode(400);
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = [SELECT ID FROM Account LIMIT 1];
        conta = new AccountRepository().obterPorId(conta.Id);
        conta.Id_Vindi__c = '12345';
        update conta;

        Test.startTest();
           ClienteVindiCallout.CustomerResponse response = new ClienteVindiCallout().deletar(conta);
        System.assertEquals(1, response.errors.size());
        Test.stopTest();

    }
}