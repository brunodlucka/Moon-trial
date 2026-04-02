@isTest
public class EfetuarDescontoRetencaoUseCaseTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @TestSetup 
    static void setup(){
        
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        insert basico;
        
        Product2 multa = TestUtils.criarProdutoMulta();

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        				   	linhaBasico.SBQQ__Renewal__c = false;
        				   	linhaBasico.SBQQ__Existing__c = false;
        					linhaBasico.IdVindiItemAssinatura__c ='872082';
                            linhaBasico.DocEntry__c = '123123';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.SBQQ__OriginalQuoteLine__c = linhaBasico.Id;
        assBasico.SBQQ__QuoteLine__c = linhaBasico.Id;
        assBasico.SBQQ__Discount__c = 0;
        insert assBasico;
        
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto, assBasico);
        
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
        request.Name = 'CriarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments	';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultarParcelinhasSAP';
        request.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'DeletaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'CriarFaturaNoPeriodoVindi';
        request.Endpoint__c = '/periods/{id}/bill';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AtualizaCobrancaVindi';
        request.Endpoint__c = '/charges/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    static void deveRetornarInformacoesDeAssinaturasVindiTest() {
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock);
        
		StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock1);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockParcela);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        
        String data = assinatura.CreatedDate.format('dd/MM/yyyy');
        StaticResourceCalloutMock mockBills = new StaticResourceCalloutMock();
        mockBills.setStaticResource('GetBillsResource');
        mockBills.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857+AND+created_at%3E='+data+'&per_page=50', mockBills);

        StaticResourceCalloutMock mockConsultarFaturasEmAbertoPorAssinatura = new StaticResourceCalloutMock();
        mockConsultarFaturasEmAbertoPorAssinatura.setStaticResource('GetBillsResource');
        mockConsultarFaturasEmAbertoPorAssinatura.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=subscription_id=566857+AND+status!=paid+AND+status!=canceled&per_page=50', mockConsultarFaturasEmAbertoPorAssinatura);

        StaticResourceCalloutMock mockConsultarTodasAsFaturasPorAssinatura = new StaticResourceCalloutMock();
        mockConsultarTodasAsFaturasPorAssinatura.setStaticResource('GetBillsResource');
        mockConsultarTodasAsFaturasPorAssinatura.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=subscription_id=566857+AND+status!=canceled&per_page=50', mockConsultarTodasAsFaturasPorAssinatura);

        StaticResourceCalloutMock mockDeletarFaturaVindi = new StaticResourceCalloutMock();
        mockDeletarFaturaVindi.setStaticResource('DeleteBillResource');
        mockDeletarFaturaVindi.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/bills/6061715', mockDeletarFaturaVindi);

        StaticResourceCalloutMock mockEmitirFaturaNoPeriodo = new StaticResourceCalloutMock();
        mockEmitirFaturaNoPeriodo.setStaticResource('PostFaturaNoPeriodoResource');
        mockEmitirFaturaNoPeriodo.setStatusCode(201);
        multiStaticMock.addRequestMock('callout:Vindi/periods/6025798/bill', mockEmitirFaturaNoPeriodo);

        StaticResourceCalloutMock mockAtualizarCobranca = new StaticResourceCalloutMock();
        mockAtualizarCobranca.setStaticResource('GetCobrancaInadimplentesResource');
        mockAtualizarCobranca.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/charges/6304519', mockAtualizarCobranca);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso Input = new EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso();
        Input.idAssinatura = assinatura.id;
        Input.idCaso = caso.id;
        Input.descontoAplicado = 8.00;
        Input.ciclosDescontados = 3.00;
        Input.cycles = 12;
        
        Test.startTest();
        EfetuarProcessoDescontoRetencaoUseCase efetuarDesconto = new EfetuarProcessoDescontoRetencaoUseCase();
        efetuarDesconto.executar(Input);  
        Test.stopTest();
        
        Item_de_manutencao__c itemDeManutencaoDescRetencao = [SELECT Id, RecordTypeId FROM Item_de_manutencao__c LIMIT 1];

        System.assertEquals(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, itemDeManutencaoDescRetencao.RecordTypeId);
    }
}