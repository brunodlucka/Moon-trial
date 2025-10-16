@isTest
public class CriarAssinaturaSAPSchedulerTest {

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
        request.Name = 'ConsultaAssinaturaSap';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        requests.add(request);


        request = new Request_Parameters__c ();
        request.Name = 'ConsultaItensAssinaturaSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CriaClienteSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        // request = new Request_Parameters__c();
        // request.Name = 'CriarParcelaSAP';
        // request.Endpoint__c = '/Invoices';
        // request.Method__c = 'POST';
        // request.TimeOut__c = 20000;
        // request.Named_Credential__c = 'SAP';
        // request.Content_Type__c = 'application/json';
        // requests.add(request);

        insert requests;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PlanId';
        empresa.Valor__c = '63984';
        insert empresa;

        Account conta = TestUtils.criarConta(false);
        conta.Cliente_Inserido_no_SAP__c = true;
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, true);

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, true);
        Id catalogoId = Test.getStandardPricebookId();

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pb = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);
        insert pb;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pb , DIARIAS);
        linhaCotacao.IdVindiItemAssinatura__c = '872082';
        insert linhaCotacao;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contrato = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoId, cotacao.Id, opt.Id);
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contrato, linhaCotacao);
    }

    @isTest
    public static void deveCriarAssinaturaNoSAPCorretamenteTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceSucess');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=ItemCode+eq+\'0000002\'', mockProductItems);
        
        // StaticResourceCalloutMock mockClienteSAP = new StaticResourceCalloutMock();
        // mockClienteSAP.setStaticResource('PostCadastroSapResource');
        // multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BusinessPartners', mockClienteSAP);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);

        StaticResourceCalloutMock mockGetAssinatura = new StaticResourceCalloutMock();
        mockGetAssinatura.setStaticResource('EmptyConsultaAssinaturaSap');
        Contract contrato = obterContrato();
        String dataInicio = String.valueOf(contrato.StartDate.addYears(-1));
        String dataFim = String.valueOf(contrato.EndDate.addYears(2));
        System.debug(dataInicio+' lmao '+ dataFim);
        System.debug('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements?$filter=BPCode+eq+%27SFDA144052%27+and+StartDate+eq+%27'+dataInicio+'%27+and+EndDate+eq+%27'+dataFim+'%27&$select=AgreementNo%2CStartDate%2CEndDate%2CDescription%2CStatus&$orderby=AgreementNo+desc');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements?$filter=BPCode+eq+%27SFDA144052%27+and+StartDate+eq+%27'+dataInicio+'%27+and+EndDate+eq+%27'+dataFim+'%27&$select=AgreementNo%2CStartDate%2CEndDate%2CDescription%2CStatus&$orderby=AgreementNo+desc', mockGetAssinatura);


        // StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        // mockParcela.setStaticResource('PostParcelaSAPResource');
        // multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

         StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        contrato = obterContrato();

        Assert.isNull(contrato.Id_Assinatura_SAP__c);

        Test.startTest();
        new CriarAssinaturaSAPScheduler().execute(null);
        Test.stopTest();

        contrato = obterContrato();

        Assert.isNotNull(contrato.Id_Assinatura_SAP__c);
     
    }

    @isTest
    public static void deveAtualizarRegistroSFTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceSucess');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=ItemCode+eq+\'0000002\'', mockProductItems);
        
        // StaticResourceCalloutMock mockClienteSAP = new StaticResourceCalloutMock();
        // mockClienteSAP.setStaticResource('PostCadastroSapResource');
        // multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BusinessPartners', mockClienteSAP);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);

        StaticResourceCalloutMock mockGetAssinatura = new StaticResourceCalloutMock();
        mockGetAssinatura.setStaticResource('ConsultaAssinaturaSap');
        Contract contrato = obterContrato();
        String dataInicio = String.valueOf(contrato.StartDate.addYears(-1));
        String dataFim = String.valueOf(contrato.EndDate.addYears(2));
        System.debug(dataInicio+' lmao '+ dataFim);
        System.debug('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements?$filter=BPCode+eq+%27SFDA144052%27+and+StartDate+eq+%27'+dataInicio+'%27+and+EndDate+eq+%27'+dataFim+'%27&$select=AgreementNo%2CStartDate%2CEndDate%2CDescription%2CStatus&$orderby=AgreementNo+desc');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements?$filter=BPCode+eq+%27SFDA144052%27+and+StartDate+eq+%27'+dataInicio+'%27+and+EndDate+eq+%27'+dataFim+'%27&$select=AgreementNo%2CStartDate%2CEndDate%2CDescription%2CStatus&$orderby=AgreementNo+desc', mockGetAssinatura);


        // StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        // mockParcela.setStaticResource('PostParcelaSAPResource');
        // multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

         StaticResourceCalloutMock mockObterAbsId = new StaticResourceCalloutMock();
        mockObterAbsId.setStaticResource('ObterAbsIdResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sql02\')/List?codibge=\'3505708\'', mockObterAbsId);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);


        Assert.isNull(contrato.Id_Assinatura_SAP__c);

        Test.startTest();
        new CriarAssinaturaSAPScheduler().execute(null);
        Test.stopTest();

        contrato = obterContrato();

        Assert.isNotNull(contrato.Id_Assinatura_SAP__c);
     
    }

    @isTest
    public static void deveLancarExcecaoParaContratoSemCotacaoTest() {
        Contract contrato = obterContrato();
        contrato.SBQQ__Quote__c = null;
        update contrato;

        Test.startTest();
        new CriarAssinaturaSAPScheduler().execute(null);
        Test.stopTest();

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        Assert.isNotNull(log);
        Assert.isTrue(log.Excecao__c.contains('Message:O contrato ' + contrato.Id + ' não possui o campo SBQQ__Quote__c preenchido.'));
    }

    @isTest
    public static void deveLancarExcecaoQuandoOClienteNaoEstiverInseridoNoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Cliente_Inserido_no_SAP__c = false;
        update conta;

        Test.startTest();
        new CriarAssinaturaSAPScheduler().execute(null);
        Test.stopTest();

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        Assert.isNotNull(log);
        Assert.isTrue(log.Excecao__c.contains('Message:A conta ' + conta.Id + ' não consta como inserida no SAP.'));
    }

    @isTest
    public static void deveLancarExcecaoQuandoHouverDivergenciaEntreOsIdsDeContaTest() {
        Account conta = TestUtils.criarConta(false);
        conta.Email__c = 'emaildiferente@emaildiferente.com';
        conta.Numero_do_Documento_1__c = '26549910080';
        insert conta;
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        cotacao.SBQQ__Account__c = conta.Id;
        update cotacao;

        Contract contrato = obterContrato();

        Test.startTest();
        new CriarAssinaturaSAPScheduler().execute(null);
        Test.stopTest();

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.debug('log de excecao >>>> ' + log);

        Assert.isNotNull(log);
        Assert.isTrue (
            log.Excecao__c.contains (
                'Message:Foi encontrada uma divergência entre o id da conta preenchido no contrato ' + contrato.Id + ' e na cotação ' + cotacao.Id + '.'
            )
        );
    }

    @isTest
    public static void criarAssinaturaSAPUseCaseConstrutorTest() {

        Log log = new Log();
        Contract contrato = [SELECT Id FROM Contract LIMIT 1];
        Account conta = [SELECT Id FROM Account LIMIT 1];
        SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];

        CriarAssinaturaSAPUseCase useCase = new CriarAssinaturaSAPUseCase(log, null, contrato, conta, quote);
    }

    private static Contract obterContrato() {
        return [SELECT Id, SBQQ__Quote__c, Id_Assinatura_SAP__c,StartDate,EndDate FROM Contract LIMIT 1];
    }

    private static SBQQ__QuoteLine__c obterLinhaDeCotacao() {
        return [SELECT Id, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c LIMIT 1];
    }
}