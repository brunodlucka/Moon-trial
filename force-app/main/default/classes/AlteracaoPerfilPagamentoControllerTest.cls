@isTest public class AlteracaoPerfilPagamentoControllerTest {
    @testSetup static void setup(){
        User UserWithRole = [SELECT id, Name, UserRole.Name FROM User WHERE  Profile.Name IN ('Administrador do Sistema', 'System Administrator') AND isActive = true LIMIT 1];
        User u;
        List<User> lstUser;
        Account acc;
        System.runAs(UserWithRole){
            acc = TestUtils.criarConta(true);
            acc.Numero_do_Documento_1__c = '39137050826';
            update acc;
            
            Contact c = TestUtils.criarContato(acc, true);
            lstUser = [SELECT Id FROM User WHERE ContactId =: c.Id];
            
            if (lstUser.isEmpty()) {
                u = new User(
                    FirstName = 'TestFN2',
                    LastName = 'TestLN2',
                    Email = 'testsf2@invalid.com',
                    ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
                    Username = 'testsf2vjkf2@invalidtest.com',
                    Title = 'TestTitle',
                    Alias = 'TeA2',
                    TimeZoneSidKey = 'America/Sao_Paulo',
                    LanguageLocaleKey = 'pt_BR',
                    LocaleSidKey = 'pt_BR',
                    EmailEncodingKey = 'UTF-8',
                    ContactId = c.Id,
                    isActive = true
                );
                insert u;                
            } else {
                u = lstUser[0];
                u.FirstName = 'TestFN2';
                u.LastName = 'TestLN2';
                u.Email = 'testsf2@invalid.com';
                u.ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id;
                u.Username = 'testsf2vjkf2@invalidtest.com';
                u.Title = 'TestTitle';
                u.Alias = 'TeA2';
                u.TimeZoneSidKey = 'America/Sao_Paulo';
                u.LanguageLocaleKey = 'pt_BR';
                u.LocaleSidKey = 'pt_BR';
                u.EmailEncodingKey = 'UTF-8';
                u.ContactId = c.Id;
                u.isActive = true;  
                
                update u;
            }
        }
        
        System.runAs(u){
            Contrato_Pai__c con = TestUtils.criarContratoPai(acc, false);
            con.Forma_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
            insert con;
        }
        
        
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
        
        request = new Request_Parameters__c();
        request.Name = 'AtualizaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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
        request.Name = 'AtualizaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ObterAbsIdPorCodigoIbge';
        request.Endpoint__c = '/SQLQueries(\'sql02\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);           
        
        insert requests;
    }
    
    @isTest static void sucessoObterInformacoesTest(){
        User u = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        
        AlteracaoPerfilPagamentoController.DadosAlteracaoDTO dados;
        
        Test.startTest();
        
        System.runAs(u){
            Contrato_Pai__c con = TestUtils.obterPrimeiroContratoPaiEncontrado();
            con.Data_Ultima_Alteracao_Forma_Pagamento__c = Date.today();
            update con;
            
            dados = AlteracaoPerfilPagamentoController.obterInformacoesDoPerfilDePagamento();
        }
        Test.stopTest();
        
        Assert.isNotNull(dados);
    }
    
    @isTest static void falhaObterInformacoesSemContratoPaiVinculadoTest(){
        User u = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        Contrato_Pai__c con = TestUtils.obterPrimeiroContratoPaiEncontrado();
        delete con;
        
        AlteracaoPerfilPagamentoController.DadosAlteracaoDTO dados;
        
        Test.startTest();
        System.runAs(u){
            dados = AlteracaoPerfilPagamentoController.obterInformacoesDoPerfilDePagamento();
            System.assert(dados == null);
        }
        Test.stopTest();
    }
    
    @isTest static void falhaObterInformacoesUsuarioDeslogadoTest(){
        AlteracaoPerfilPagamentoController.DadosAlteracaoDTO dados;

        Test.startTest();
        dados = AlteracaoPerfilPagamentoController.obterInformacoesDoPerfilDePagamento();
        System.assert(dados == null);
        Test.stopTest();
    }
    
    @isTest static void sucessoEnviarDadosAlteradosCreditoTest(){
        string payload = '{"chavePublicaVindi":"KZxCfyx3eyy7BcNPOmPDdViwFIxSK-MY8fMBtdl6m44","dadosCadastrais":{"clienteVindiId":"1270306","cpf":"39137050826","nome":"Marcella","sobreNome":"Pessutto Sereasa"},"dadosPagamento":{"nomeTitularCartao":"teste","numeroCartao":"5555555555555557","bandeiraCartao":"mastercard","validadeCartao":"2021-12","codigoSegurancaCartao":"123","tipoPagamento":"Cartão de Crédito"},"dataAlteracao":"2022-03-17","endpointTokenizacao":"https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles","perfilPagamentoAtual":"Cartão de Crédito"}';
        AlteracaoPerfilPagamentoController.DadosAlteracaoDTO dados = (AlteracaoPerfilPagamentoController.DadosAlteracaoDTO)Json.deserialize(payload, AlteracaoPerfilPagamentoController.DadosAlteracaoDTO.class);
        
        System.assert(String.isBlank(dados.dadosPagamento.agencia));
        System.assert(String.isBlank(dados.dadosPagamento.banco));
        System.assert(String.isBlank(dados.dadosPagamento.contaCorrente));
        System.assert(String.isBlank(dados.dadosPagamento.dataVencimentoDebitoConta));
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:39137050826&sort_by=created_at&sort_order=desc', clienteGetMock);
        
        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);
        
        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock);
        
        StaticResourceCalloutMock mockLoginSAP = new StaticResourceCalloutMock();
        mockLoginSAP.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSAP);
        
        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);  
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto('Atualizar dados bancários','AS-0012', 'Agência;Central de Reservas;Cobrança;Ouvidoria;Retenção;SAC',true);
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        String s = 'callout:SAP/BusinessPartners(\''+acc.id_Sap__c+'\')';
        StaticResourceCalloutMock atualizarSAPMock = new StaticResourceCalloutMock();
        atualizarSAPMock.setStaticResource('GetAtualizarPagamentoCreditoSAP');
        multiStaticMock.addRequestMock(s, atualizarSAPMock);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        AlteracaoPerfilPagamentoController.RespostaDTO resposta = AlteracaoPerfilPagamentoController.enviarDadosAlterados(dados);
        Test.stopTest();
        
        System.assertEquals('SUCESSO', resposta.status);
    }
    
    @isTest static void sucessoEnviarDadosAlteradosDebitoTest(){
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contratoPai.Forma_Pagamento__c = ContratoPaiPickListsValues.DEBITO_CONTA;
        update contratoPai;

        string payload = '{"chavePublicaVindi":"KZxCfyx3eyy7BcNPOmPDdViwFIxSK-MY8fMBtdl6m44","dadosCadastrais":{"clienteVindiId":"1270306","cpf":"39137050826","nome":"Marcella","sobreNome":"Pessutto Sereasa"},"dadosPagamento":{"nomeTitularCartao":"","numeroCartao":"","validadeCartao":"","codigoSegurancaCartao":"","banco":"itau","agencia":"4545","contaCorrente":"45544-4","dataVencimentoDebitoConta":"2022-01-07", "tipoPagamento":"Débito em Conta"},"dataAlteracao":"2022-03-17","dateAltOutput":"17/03/2022","endpointTokenizacao":"https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles","perfilPagamentoAtual":"Débito em Conta"}';
        AlteracaoPerfilPagamentoController.DadosAlteracaoDTO dados = (AlteracaoPerfilPagamentoController.DadosAlteracaoDTO)Json.deserialize(payload, AlteracaoPerfilPagamentoController.DadosAlteracaoDTO.class);
        
        System.assert(String.isBlank(dados.dadosPagamento.nomeTitularCartao));
        System.assert(String.isBlank(dados.dadosPagamento.numeroCartao));
        System.assert(String.isBlank(dados.dadosPagamento.validadeCartao));
        System.assert(String.isBlank(dados.dadosPagamento.bandeiraCartao));
        System.assert(String.isBlank(dados.dadosPagamento.codigoSegurancaCartao));
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:39137050826&sort_by=created_at&sort_order=desc', clienteGetMock);
        
        Account acc = TestUtils.obterPrimeiraContaEncontrada();       
        
        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PutCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers/1000001', clientePostMock);
        
        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);
        
        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock);
        
        StaticResourceCalloutMock mockLoginSAP = new StaticResourceCalloutMock();
        mockLoginSAP.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSAP);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);  
        
        String s = 'callout:SAP/BusinessPartners(\''+acc.id_Sap__c+'\')';
        StaticResourceCalloutMock atualizarSAPMock = new StaticResourceCalloutMock();
        atualizarSAPMock.setStaticResource('GetAtualizarPagamentoCreditoSAP');
        multiStaticMock.addRequestMock(s, atualizarSAPMock);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto('Atualizar dados bancários','AS-0012', 'Agência;Central de Reservas;Cobrança;Ouvidoria;Retenção;SAC',true);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        AlteracaoPerfilPagamentoController.RespostaDTO resposta = AlteracaoPerfilPagamentoController.enviarDadosAlterados(dados);
        System.debug(resposta);
        Test.stopTest();
        
        System.assertEquals('SUCESSO', resposta.status);
    }
    
        @isTest static void excecaoEnviarDadosTest(){
        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contratoPai.Forma_Pagamento__c = ContratoPaiPickListsValues.DEBITO_CONTA;
        update contratoPai;

        string payload = '{"chavePublicaVindi":"KZxCfyx3eyy7BcNPOmPDdViwFIxSK-MY8fMBtdl6m44","dadosCadastrais":{"clienteVindiId":"1270306","cpf":"39137050826","nome":"Marcella","sobreNome":"Pessutto Sereasa"},"dadosPagamento":{"nomeTitularCartao":"","numeroCartao":"","validadeCartao":"","codigoSegurancaCartao":"","banco":"Itaú","agencia":"4545","contaCorrente":"45544-4","dataVencimentoDebitoConta":"2022-01-07","tipoPagamento":"Débito em Conta"},"dataAlteracao":"2022-03-17","dateAltOutput":"17/03/2022","endpointTokenizacao":"https://sandbox-app.vindi.com.br/api/v1/public/payment_profiles","perfilPagamentoAtual":"Débito em Conta"}';
        AlteracaoPerfilPagamentoController.DadosAlteracaoDTO dados = (AlteracaoPerfilPagamentoController.DadosAlteracaoDTO)Json.deserialize(payload, AlteracaoPerfilPagamentoController.DadosAlteracaoDTO.class);
        
        System.assert(String.isBlank(dados.dadosPagamento.nomeTitularCartao));
        System.assert(String.isBlank(dados.dadosPagamento.numeroCartao));
        System.assert(String.isBlank(dados.dadosPagamento.validadeCartao));
        System.assert(String.isBlank(dados.dadosPagamento.bandeiraCartao));
        System.assert(String.isBlank(dados.dadosPagamento.codigoSegurancaCartao));
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock clienteGetMock = new StaticResourceCalloutMock();
        clienteGetMock.setStaticResource('GetCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers?query=registry_code:39137050826&sort_by=created_at&sort_order=desc', clienteGetMock);

        StaticResourceCalloutMock clientePostMock = new StaticResourceCalloutMock();
        clientePostMock.setStaticResource('PutCustomerResource');
        multiStaticMock.addRequestMock('callout:Vindi/customers/1000001', clientePostMock);
        
        StaticResourceCalloutMock perfilPagamentoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoPostMock.setStaticResource('PostPaymentProfileResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles', perfilPagamentoPostMock);
        
        StaticResourceCalloutMock perfilPagamentoVerificacaoPostMock = new StaticResourceCalloutMock();
        perfilPagamentoVerificacaoPostMock.setStaticResource('PostPaymentProfileVerifySuccessResource');
        multiStaticMock.addRequestMock('callout:Vindi/payment_profiles/754324/verify', perfilPagamentoVerificacaoPostMock);
        
        StaticResourceCalloutMock mockLoginSAP = new StaticResourceCalloutMock();
        mockLoginSAP.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSAP);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);  
        
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Cliente_Inserido_no_SAP__c = false;
        update acc;
        String s = 'callout:SAP/BusinessPartners(\'888\')';
        StaticResourceCalloutMock atualizarSAPMock = new StaticResourceCalloutMock();
        atualizarSAPMock.setStaticResource('GetFalhaAtualizarClienteSap');
        multiStaticMock.addRequestMock(s, atualizarSAPMock);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Test.startTest();
        AlteracaoPerfilPagamentoController.RespostaDTO resposta = AlteracaoPerfilPagamentoController.enviarDadosAlterados(dados);
        System.debug(resposta);
        Test.stopTest();
        
        System.assertEquals('EXCECAO', resposta.status);
    }
}