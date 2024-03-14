@IsTest
public class EfetuarProcessosAdesaoAssinaturaTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void criarDados(){
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Contrato_Trigger__c = true;
        checkBoxTrigger.Contrato_Flow__c = false;
		checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;
		List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'CriarAssinaturaSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'ObterAbsIdPorCodigoIbge';
        request.Endpoint__c = '/SQLQueries(\'sql02\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);        

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'LoginSAP';
        request2.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.UserName_Login_SAP__c = 'SBOMONTREAL';
        request2.Password_Login_SAP__c = 'Jarvis';
        request2.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request2);

		Request_Parameters__c request3 = new Request_Parameters__c ();
        request3.Name = 'CriarAssinaturaVindi';
        request3.Endpoint__c = 'https://sandbox-app.vindi.com.br/api/v1/subscriptions/';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'POST';
        request3.TimeOut__c = 20000;
        //request3.Named_Credential__c = 'Vindi';
        requests.add(request3);

        Request_Parameters__c request4 = new Request_Parameters__c ();
        request4.Name = 'ConsultaItensAssinaturaSAP';
        request4.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/items';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'GET';
        request4.TimeOut__c = 20000;
        requests.add(request4);

 		Request_Parameters__c request5 = new Request_Parameters__c();
        request5.Name = 'CriaClienteSAP';
        request5.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/BusinessPartners';
        request5.Content_Type__c = 'Application/json';
        request5.Method__c = 'POST';
        request5.TimeOut__c = 20000;
        requests.add(request5);

        request = new Request_Parameters__c();
        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        Request_Parameters__c request6 = new Request_Parameters__c();
        request6.Name = 'CriarParcelaSAP';
        request6.Endpoint__c = '/Invoices';
        request6.Method__c = 'POST';
        request6.TimeOut__c = 20000;
        request6.Named_Credential__c = 'SAP';
        request6.Content_Type__c = 'application/json';
        requests.add(request6);
        
        insert requests;
        
        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PlanId';
        empresa.Valor__c = '63984';
        insert empresa;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
      
        Product2 produto2 = TestUtils.criarProdutoCompletoDuplo();
        produto2.IdSAP__c = '000439';
        insert produto2;

        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto2, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linhaDeCotacao2 = TestUtils.criarLinhaDeCotacao(quote, produto2, entradaTabelaPreco2, 7);
        insert linhaDeCotacao2;

        Opportunity op = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, false);
        op.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        insert op;
    }

    @isTest
    static void cadastrarAssinaturaSAP_TESTESucesso() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);

        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceSucess');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=Properties1+eq+\'Y\'', mockProductItems);        
        
        StaticResourceCalloutMock mockAssinaturaVindi = new StaticResourceCalloutMock();
        mockAssinaturaVindi.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/subscriptions/', mockAssinaturaVindi);
		
        StaticResourceCalloutMock mockClienteSAP = new StaticResourceCalloutMock();
        mockClienteSAP.setStaticResource('PostCadastroSapResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BusinessPartners', mockClienteSAP);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);
        
        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);
        
         StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c quoteline = TestUtils.obterPrimeiraQuoteLineEncontrada();
        List<SBQQ__QuoteLine__c> quotelines = new List<SBQQ__QuoteLine__c>();
        quotelines.add(quoteline);
        Contrato_Pai__c contratoPai= TestUtils.obterPrimeiroContratoPaiEncontrado();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        quote.SBQQ__Opportunity2__c = op.Id;
        quote.Recorrencia__c = 'Anual - Cartão de crédito';
        quote.Parcelamento__c = '12';
        update quote;
        Id bookPadraoId = Test.getStandardPricebookId();

        List<Contract> contracts = new List<Contract>();
        contracts.add(TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId, String.valueOf(quote.Id), String.valueOf(op.Id)));
               
        Test.startTest();
        Test.enableChangeDataCapture();
        insert contracts;
        Test.getEventBus().deliver();
        test.stopTest();
        
        SBQQ__QuoteLine__c linhaComParcelaSAP = [SELECT Id, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c ];
        Contract contratoAtualizado = TestUtils.obterPrimeiroContratoEncontrado();
        System.assertEquals('5015660', linhaComParcelaSAP.DocEntry__c);
    	System.assertEquals('4319244', linhaComParcelaSAP.DocNum__c);
    	System.assertEquals('7245385', linhaComParcelaSAP.TransNum__c);
        System.assertEquals('620783', contratoAtualizado.ID_Assinatura_SAP__c);
        conta = TestUtils.obterPrimeiraContaEncontrada();
        System.assert(conta.Cliente_Inserido_no_SAP__c);
    }
    
    @isTest
    static void cadastrarAssinaturaSAP_OPORTUNIDADE_NAO_E_ADESAO_REATIVACAO_TESTESucesso() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceSucess');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=Properties1+eq+\'Y\'', mockProductItems);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        StaticResourceCalloutMock mockAssinaturaVindi = new StaticResourceCalloutMock();
        mockAssinaturaVindi.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/subscriptions/', mockAssinaturaVindi);
		
        StaticResourceCalloutMock mockClienteSAP = new StaticResourceCalloutMock();
        mockClienteSAP.setStaticResource('PostCadastroSapResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BusinessPartners', mockClienteSAP);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Cliente_Inserido_no_SAP__c = true;
		update conta;
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c quoteline = TestUtils.obterPrimeiraQuoteLineEncontrada();
        List<SBQQ__QuoteLine__c> quotelines = new List<SBQQ__QuoteLine__c>();
        quotelines.add(quoteline);
        Contrato_Pai__c contratoPai= TestUtils.obterPrimeiroContratoPaiEncontrado();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        op.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO_DIARIAS;
        update op;
        quote.SBQQ__Opportunity2__c = op.Id;
        update quote;
        Id bookPadraoId = Test.getStandardPricebookId();

        test.startTest();
        Test.enableChangeDataCapture();
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, bookPadraoId, String.valueOf(quote.Id), String.valueOf(op.Id));
        Test.getEventBus().deliver();
        test.stopTest();
        
        Contract contratoAtualizado = [SELECT Id, Id_Assinatura_SAP__C FROM Contract LIMIT 1];
        System.assertEquals(null, contratoAtualizado.ID_Assinatura_SAP__c);
    }

 	@isTest
    static void cadastrarAssinaturaSAP_CONTA_NAO_EXISTE_NO_SAP_TESTE() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mockAssinaturaVindi = new StaticResourceCalloutMock();
        mockAssinaturaVindi.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/subscriptions/', mockAssinaturaVindi);
		
        StaticResourceCalloutMock mockClienteSAP = new StaticResourceCalloutMock();
        mockClienteSAP.setStaticResource('PostCadastroSapFalhaResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BusinessPartners', mockClienteSAP);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c quoteline = TestUtils.obterPrimeiraQuoteLineEncontrada();
        List<SBQQ__QuoteLine__c> quotelines = new List<SBQQ__QuoteLine__c>();
        quotelines.add(quoteline);
        Contrato_Pai__c contratoPai= TestUtils.obterPrimeiroContratoPaiEncontrado();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        quote.SBQQ__Opportunity2__c = op.Id;
        update quote;
        Id bookPadraoId = Test.getStandardPricebookId();

        test.startTest();
        Test.enableChangeDataCapture();
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, bookPadraoId, String.valueOf(quote.Id), String.valueOf(op.Id));
        Test.getEventBus().deliver();
        test.stopTest();
        
		Contract contratoAtualizado = [SELECT Id, Id_Assinatura_SAP__C FROM Contract LIMIT 1];
        System.assertEquals(null, contratoAtualizado.ID_Assinatura_SAP__c);
    }

	@isTest
    static void cadastrarAssinaturaSAP_PRODUCT_ITEMS_RETORNOU_FALHA_TESTE() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock mockAssinaturaVindi = new StaticResourceCalloutMock();
        mockAssinaturaVindi.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/subscriptions/', mockAssinaturaVindi);
        
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceFail');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=Properties1+eq+\'Y\'', mockProductItems);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        StaticResourceCalloutMock mockClienteSAP = new StaticResourceCalloutMock();
        mockClienteSAP.setStaticResource('PostCadastroSapFalhaResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BusinessPartners', mockClienteSAP);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        SBQQ__QuoteLine__c quoteline = TestUtils.obterPrimeiraQuoteLineEncontrada();
        List<SBQQ__QuoteLine__c> quotelines = new List<SBQQ__QuoteLine__c>();
        quotelines.add(quoteline);
        Contrato_Pai__c contratoPai= TestUtils.obterPrimeiroContratoPaiEncontrado();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        quote.SBQQ__Opportunity2__c = op.Id;
        update quote;
        Id bookPadraoId = Test.getStandardPricebookId();

        test.startTest();
        Test.enableChangeDataCapture();
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, bookPadraoId, String.valueOf(quote.Id), String.valueOf(op.Id));
        Test.getEventBus().deliver();
        test.stopTest();
        
		Contract contratoAtualizado = [SELECT Id, Id_Assinatura_SAP__C FROM Contract LIMIT 1];
        System.assertEquals(null, contratoAtualizado.ID_Assinatura_SAP__c);
    }
}