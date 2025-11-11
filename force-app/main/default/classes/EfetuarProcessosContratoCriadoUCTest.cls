@isTest 
public class EfetuarProcessosContratoCriadoUCTest {

    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;
    
    static void criarAssinaturaSAPSemTrigger(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        
        Product2 multa = TestUtils.criarProdutoMulta();

        List<Product2> listaProdutos = new List<Product2>{basico, multa};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, multa, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        				   linhaBasico.SBQQ__Renewal__c = false;
        				   linhaBasico.SBQQ__Existing__c = false;
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, multa, bookCompleto, 10);
                		   linhaCompleto.SBQQ__Renewal__c = false;
        				   linhaCompleto.SBQQ__Existing__c = false;
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linhaBasico, linhaCompleto};
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        //SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico};
        insert assinaturas;
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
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
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'CriarAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    static void setupDadosCriarAssinaturaSAP(){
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
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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
        
        Request_Parameters__c request6 = new Request_Parameters__c();
        request6.Name = 'CriarParcelaSAP';
        request6.Endpoint__c = '/Invoices';
        request6.Method__c = 'POST';
        request6.TimeOut__c = 20000;
        request6.Named_Credential__c = 'SAP';
        request6.Content_Type__c = 'application/json';
        requests.add(request6);
        
        request = new Request_Parameters__c ();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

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

    static void setupAlteracaoAssinatura() {
        
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, false);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, false);
        cotacao.SBQQ__Account__c = conta.Id;
        insert cotacao;
        opt.SBQQ__PrimaryQuote__c = cotacao.Id;
        opt.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO_DIARIAS;
        opt.Bypass_Validacao__c = true;
        opt.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opt.Carencia__c = '1 Parcela';
        opt.Origem_da_Oportunidade__c = OpportunityPickListsValues.COMUNIDADE;
        insert opt;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = 'https://sandbox-app.vindi.com.br/api/v1/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = 'https://sandbox-app.vindi.com.br/api/v1/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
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

        request = new Request_Parameters__c ();
        request.Name = 'ConsultaItensAssinaturaSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarAssinaturaSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        checkBoxTrigger.Contrato_Trigger__c = true;
        checkBoxTrigger.Contrato_Flow__c = false;
        checkBoxTrigger.Contrato_Pai_Flow__c = true;
        insert checkBoxTrigger;

        Id catalogoId = Test.getStandardPricebookId();
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pb = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);
        insert pb;

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pb , DIARIAS);
        linhaCotacao.Desconto_do_cupom__c = 10;
        linhaCotacao.SBQQ__Discount__c = 10;
        insert linhaCotacao;

        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        op.CiclosDePagamento__c = 12;
        op.Origem_da_Oportunidade__c = OpportunityPickListsValues.SITE;
        update op;
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        quote.SBQQ__Opportunity2__c = op.Id;
        quote.Recorrencia__c = 'Mensal';
        quote.Parcelamento__c = '1';
        update quote;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contrato = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoId);
        contrato.SBQQ__Opportunity__c = op.Id;
        contrato.SBQQ__Quote__c = quote.Id;
        insert contrato;
    }

    @isTest
    static void criarAssinaturaSAPTest() {
        criarAssinaturaSAPSemTrigger();
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;

        Contrato_Pai__c contratoPai = new ContratoPaiRepository().obterPor(conta.Id);
        contratoPai.Forma_Pagamento__c = 'Débito em Conta';
        update contratoPai;

        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;

        Empresa__c configuracao = new Empresa__c();
        configuracao.Name = 'PlanId';
        configuracao.Valor__c = '63984';
        insert configuracao;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EfetuarProcessosContratoCriadoUseCase.iniciar(contrato.Id);
        Test.stopTest();
        
        Contract contratoAtualizado = [SELECT Id, Id_Assinatura_SAP__C FROM Contract LIMIT 1];        
      
        System.assertEquals('621703', contratoAtualizado.ID_Assinatura_SAP__c);
    }

    @isTest
    static void cadastrarAssinaturaSAPTrigger_TESTESucesso() {
        setupDadosCriarAssinaturaSAP();
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceSucess');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=ItemCode+eq+\'0000002\'', mockProductItems);       
        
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

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);

        StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);

        Date diaInicio = Date.newInstance(2024, 5, 23);        
        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockListPeriodos = new  PeriodoVindiCalloutTest.MockPeriodGetListRequest(diaInicio, 200);

        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=566857&sort_by=cycle&sort_order=desc&per_page=1', mockListPeriodos);

        PeriodoVindiCallout.Period targetPeriod =  mockListPeriodos.periods.get(0);

        PeriodoVindiCalloutTest.MockPeriodUpdateRequest mockUpdateRequest = new PeriodoVindiCalloutTest.MockPeriodUpdateRequest(targetPeriod, 200);

        multiStaticMock.addRequestMock('callout:Vindi/periods/' + targetPeriod.id, mockUpdateRequest);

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
    static void adicionarDiariasDentroDoLimiteTest() {
        setupAlteracaoAssinatura();
        criarMocksDeSucessoAlteracaoAssinatura();

        Id contratoId = [SELECT Id FROM Contract LIMIT 1].Id;

        Test.startTest();
        EfetuarProcessosContratoCriadoUseCase.iniciar(contratoId);
        Test.stopTest();
    }

    @isTest
    public static void deveEfetuarProcessoDeAlteracaoDeAntecipacaoDeRetonacaoTest() {
        setupAlteracaoAssinatura();
        criarMocksDeSucessoAlteracaoAssinatura();

        Id catalogoId = Test.getStandardPricebookId();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        quote.SBQQ__Opportunity2__c = op.Id;
        quote.Recorrencia__c = 'Mensal';
        quote.Parcelamento__c = '1';
        update quote;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contrato = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoId);
        contrato.SBQQ__Opportunity__c = op.Id;
        contrato.SBQQ__Quote__c = quote.Id;
        insert contrato;

        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        SBQQ__Subscription__c assinaturaRenovacao = TestUtils.criarAssinatura(true, conta, produto, contrato);
        op.Assinatura_para_Antecipacao_de_Renovacao__c = assinaturaRenovacao.Id;
        op.CiclosDePagamento__c = 12;
        op.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;
        update op;

        Test.startTest();
        EfetuarProcessosContratoCriadoUseCase.iniciar(contrato.Id);
        Test.stopTest();

        SBQQ__Subscription__c assinaturaAtualizada = [SELECT Id FROM SBQQ__Subscription__c LIMIT 1];

        Assert.isNotNull(assinaturaAtualizada);
    }


    private static void criarMocksDeSucessoAlteracaoAssinatura() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock addProdutos = new StaticResourceCalloutMock();
        addProdutos.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/product_items', addProdutos);

        StaticResourceCalloutMock addDescontos = new StaticResourceCalloutMock();
        addDescontos.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/discounts', addDescontos);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=subscription_id:566857&sort_by=created_at&sort_order=desc', mock2);

        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=subscription_id:566857&sort_by=created_at&sort_order=desc&per_page=50', mock3);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceSucess');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=ItemCode+eq+\'0000002\'', mockProductItems);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }

}