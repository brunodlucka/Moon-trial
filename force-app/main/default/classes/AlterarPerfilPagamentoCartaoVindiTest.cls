@isTest public class AlterarPerfilPagamentoCartaoVindiTest {
    
    @TestSetup static void setup() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ConsultaClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'CriaClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c ();
        request.Name = 'AtualizaClienteVindi';
        request.Endpoint__c = '/customers';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c ();
        request.Name = 'CriaPerfilPagamentoVindi';
        request.Endpoint__c = '/payment_profiles';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c ();
        request.Name = 'ExcluirPerfilPagamentoVindi';
        request.Endpoint__c = '/payment_profiles';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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

        request = new Request_Parameters__c();
        request.Name = 'ObterAbsIdPorCodigoIbge';
        request.Endpoint__c = '/SQLQueries(\'sql02\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);           
        
        request = new Request_Parameters__c();
        request.Name = 'AtualizaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        insert requests;
        
        Account conta = TestUtils.criarConta(true);
        conta.Numero_do_Documento_1__c = '40048847054';
        update conta;
        TestUtils.criarContato(conta, true);
        TestUtils.criarContratoPai(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        TestUtils.criarCotacao(opp, OpportunityPickListsValues.DEBITO_CONTA, true);
    }
    
    
    @IsTest static void sucessoIntegracaoAlteracaoPagamentoTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        PerfilPagamentoVindiCallOut pgCallout = new PerfilPagamentoVindiCallOut();
        ClienteSAPCallout clienteSapCallout = new ClienteSAPCallout();
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);
        
        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);

        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);
        
        StaticResourceCalloutMock atualizarSAPMock = new StaticResourceCalloutMock();
        atualizarSAPMock.setStaticResource('GetAtualizarPagamentoCreditoSAP');
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners(\'' + acc.id_Sap__c + '\')', atualizarSAPMock);
        
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);          
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        AlteracaoPerfilPagamentoUseCase.Resposta resposta = New AlteracaoPerfilPagamentoUseCase(obterParametrosParaProcessoDeComunicacaoVindi(), true).iniciar();
        System.debug(resposta);
        Test.stopTest();
        
        System.assertEquals('SUCESSO', resposta.status);
    }
    
    @IsTest static void falhaDataUltimaAlteracaoPagamentoTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        PerfilPagamentoVindiCallOut pgCallout = new PerfilPagamentoVindiCallOut();
        Contrato_Pai__c contr = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contr.Data_Ultima_Alteracao_Forma_Pagamento__c = System.today();
        update contr;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);
        
        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);

        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        AlteracaoPerfilPagamentoUseCase.Resposta resposta = New AlteracaoPerfilPagamentoUseCase(obterParametrosParaProcessoDeComunicacaoVindi(), true).iniciar();
        System.debug(resposta);
        Test.stopTest();
        
        System.assertEquals('VALIDACAO', resposta.status);
    }
    
    @IsTest static void falhaPerfilPagamentoVindiTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);

        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);
        
        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PutCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers/1000001', clientePostMock);

        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('Unprocessable422Resource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        AlteracaoPerfilPagamentoUseCase.Resposta resposta = New AlteracaoPerfilPagamentoUseCase(obterParametrosParaProcessoDeComunicacaoVindi(), true).iniciar();
        System.debug(resposta);
        Test.stopTest();
        
        System.assertEquals('VALIDACAO', resposta.status);
    }
    
    @IsTest static void falhaValidacaoCartaoCreditoVindiTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);

        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('Unprocessable422Resource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);
        
        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PostCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers', clientePostMock);

        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        AlteracaoPerfilPagamentoUseCase.Resposta resposta = New AlteracaoPerfilPagamentoUseCase(obterParametrosParaProcessoDeComunicacaoVindi(), true).iniciar();
        System.debug(resposta);
        Test.stopTest();
        
        System.assertEquals('VALIDACAO', resposta.status);
    }
    
    @IsTest static void cartaoDeCreditoInvalidoNaEntidadeEmissoraVindiTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerEmpty');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);

        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifyFailResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);
        
        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PostCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers', clientePostMock);

        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);
        
        StaticResourceCalloutMock perfilPagamentoDeleteMock = new StaticResourceCalloutMock();
        perfilPagamentoDeleteMock.setStaticResource('DeletePaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324', perfilPagamentoDeleteMock);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        AlteracaoPerfilPagamentoUseCase.Resposta resposta = New AlteracaoPerfilPagamentoUseCase(obterParametrosParaProcessoDeComunicacaoVindi(), true).iniciar();
        System.debug(resposta);
        Test.stopTest();
        
        System.assertEquals('VALIDACAO', resposta.status);
    }
    
    @IsTest static void falhaIntegracaoDeAtualizacaoDeClienteTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('CustomerResourceBadRequest');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', clienteGetMock);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        AlteracaoPerfilPagamentoUseCase.Resposta resposta = New AlteracaoPerfilPagamentoUseCase(obterParametrosParaProcessoDeComunicacaoVindi(), true).iniciar();
        System.debug(resposta);
        Test.stopTest();
        
        System.assertEquals('VALIDACAO', resposta.status);
    }
    
    private static EnvioDadosBancarioVindiUseCase.ParametrosProcesso obterParametrosParaProcessoDeComunicacaoVindi() {
        EnvioDadosBancarioVindiUseCase.ParametrosProcesso requisicao = new EnvioDadosBancarioVindiUseCase.ParametrosProcesso();
        requisicao.paymentProfileToken = '_qlrByk4IPP9QkNyIDys2vuQVtxHL_YKeV2h4t1z9hn';
        requisicao.nome = 'Zinedine';
        requisicao.sobreNome = 'Zidane';
        requisicao.cpf = '40048847054';
        requisicao.clienteVindiId = '9686898';
        requisicao.incrementaCodigoOptanteBradesco = false;
        
        return requisicao;
    }
}