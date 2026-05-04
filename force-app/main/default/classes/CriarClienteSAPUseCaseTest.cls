@isTest
public class CriarClienteSAPUseCaseTest {
  public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
	public static final Integer DIARIAS = 7;

    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Contrato_Pai__c cont = TestUtils.criarContratoPai(conta, true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, true);
        opt.Data_de_Vencimento__c = '2022-02-10';
        opt.SBQQ__PrimaryQuote__c = cotacao.Id;
        opt.Type = AccountPickListsValues.PROSPECT;
        opt.Bypass_Validacao__c = true;
        opt.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opt.Carencia__c = '1 Parcela';
        opt.Banco__c = 'itau';
        update opt;
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'CriarAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'CriaClienteSAP';
        request.Endpoint__c = '/BusinessPartners';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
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

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        checkBoxTrigger.Contrato_Trigger__c = true;
        checkBoxTrigger.Contrato_Flow__c = false;
        insert checkBoxTrigger;
        
        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PlanId';
        empresa.Valor__c = '63984';
        insert empresa;
        
        Id catalogoId = Test.getStandardPricebookId();
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pb = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);
        insert pb;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pb , DIARIAS);
        insert linhaCotacao;
    }

    @isTest
    static void contratoCriadoDeveIntegrarClienteNoSAPTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockCadastro = new StaticResourceCalloutMock();
        mockCadastro.setStaticResource('PostCadastroSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BusinessPartners', mockCadastro);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Opportunity opt = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opt.StageName = OpportunityPickListsValues.FECHADOGANHO;
        opt.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        update opt;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        
        test.startTest();
        Test.enableChangeDataCapture();
        Contract contrato = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opt.Id);
        Test.getEventBus().deliver();
        test.stopTest();
        
        conta = TestUtils.obterPrimeiraContaEncontrada();
        System.assert(conta.Cliente_Inserido_no_SAP__c);
    }
}