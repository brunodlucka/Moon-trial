/**
 * @Author: Bruno Pereira
 * @Descrição: 
 * @Data:29/09/2021
 */

@isTest
public class CriarAssinaturaVindiUseCaseTest {
 public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Decimal PRECO = 30.0;
	public static final Integer DIARIAS = 7;

    @TestSetup
    static void setup() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, false);
        opt.Banco__c = VindiUtils.ITAU;
        insert opt;
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, true);
        opt.Data_de_Vencimento__c = '2022-02-10';
        opt.SBQQ__PrimaryQuote__c = cotacao.Id;
        opt.Type = AccountPickListsValues.PROSPECT;
        opt.Bypass_Validacao__c = true;
        opt.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        opt.Carencia__c = '1 Parcela';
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
        request.Name = 'ReemiteCobrancaVindi';
        request.Endpoint__c = '/charges/';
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
        
        request = new Request_Parameters__c ();
        request.Name = 'CriarAssinaturaSAP';
        request.Endpoint__c = '/BlanketAgreements';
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
        
        request = new Request_Parameters__c ();
        request.Name = 'ConsultaItensAssinaturaSAP';
        request.Endpoint__c = '/items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        insert requests;
        

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        checkBoxTrigger.Contrato_Trigger__c = true;
        checkBoxTrigger.Contrato_Flow__c = false;
        checkBoxTrigger.Contrato_Pai_Flow__c = true;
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
    static void contratoAdesaoDeveIntegrarAssinaturaVindiTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);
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
        TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opt.Id);
        Test.getEventBus().deliver();
        test.stopTest();

        System.debug('Leo debug test...');
        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.debug(logs);

        conta = TestUtils.obterPrimeiraContaEncontrada();
        System.assertEquals('Cliente', conta.Type);
        SBQQ__QuoteLine__c linhaAssinatura = [SELECT IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__r.IdVindi__c = '159907' LIMIT 1];
        System.assertEquals('767162', linhaAssinatura.IdVindiItemAssinatura__c);
    }
    
    @isTest
    static void contratoReativacaoDeveIntegrarAssinaturaVindiTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Opportunity opt = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opt.StageName = OpportunityPickListsValues.FECHADOGANHO;
        opt.Tipo_da_Oportunidade__c = OpportunityPickListsValues.REATIVACAO;
        update opt;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        
        test.startTest();
        Test.enableChangeDataCapture();
        TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opt.Id);
        Test.getEventBus().deliver();
        test.stopTest();

        System.debug('Leo debug test 2...');
        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.debug(logs);
        
        conta = TestUtils.obterPrimeiraContaEncontrada();
        System.assertEquals('Cliente', conta.Type);
        SBQQ__QuoteLine__c linhaAssinatura = [SELECT IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Product__r.IdVindi__c = '159907' LIMIT 1];
        System.assertEquals('767162', linhaAssinatura.IdVindiItemAssinatura__c);
    }
    
    @isTest
    public static void linhaDeCotacaoComDescontoDeveSalvarIdVindiDesconto_Test() {
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaComDescontoResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions', mockAssinatura);

        StaticResourceCalloutMock mockReissue = new StaticResourceCalloutMock();
        mockReissue.setStaticResource('PostReissueResource');
        multiStaticMock.addRequestMock('callout:Vindi/charges/5579190/reissue', mockReissue);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        Product2 produto2 = TestUtils.criarProdutoCompletoDuplo();
        insert produto2;
        
        Id catalogoId = Test.getStandardPricebookId();
        
        PricebookEntry pb2 = TestUtils.criarPricebookEntry(catalogoId, produto2, PRECO);
        insert pb2;
        
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        
        SBQQ__QuoteLine__c linhaCotacao2 = TestUtils.criarLinhaDeCotacao(quote, produto2, pb2 , DIARIAS);
        insert linhaCotacao2;
        
        Opportunity opt = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opt.StageName = OpportunityPickListsValues.FECHADOGANHO;
        opt.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        update opt;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        
        test.startTest();
        Test.enableChangeDataCapture();
        TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opt.Id);
        Test.getEventBus().deliver();
        test.stopTest();

        System.debug('Leo debug test 3...');
        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.debug(logs);
        
        conta = TestUtils.obterPrimeiraContaEncontrada();
        System.assertEquals('Cliente', conta.Type);
        SBQQ__QuoteLine__c linhaAssinatura = [SELECT Id, IdVindiItemAssinatura__c, IdVindiItemAssinaturaDesconto__c FROM SBQQ__QuoteLine__c WHERE IdVindiItemAssinaturaDesconto__c != null];
        System.assertEquals('767162', linhaAssinatura.IdVindiItemAssinatura__c);
        System.assertEquals('75406', linhaAssinatura.IdVindiItemAssinaturaDesconto__c);
    }

    @isTest
    static void accountDeveManterOCampoTypeComoProspectQuadoOcorrerfalhaNaCriacaoDeAssinaturaNaVindiTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaFailResource');
        Test.setMock(HttpCalloutMock.class, mock);
        
        Opportunity opt = TestUtils.obterPrimeiraOportunidadeEncontrada();
        opt.StageName = OpportunityPickListsValues.FECHADOGANHO;
        opt.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        update opt;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        conta = TestUtils.obterPrimeiraContaEncontrada();

        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        conta = TestUtils.obterPrimeiraContaEncontrada();
        
        test.startTest();
        Test.enableChangeDataCapture();
        Contract contrato = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opt.Id);
        Test.getEventBus().deliver();
        test.stopTest();

        conta = TestUtils.obterPrimeiraContaEncontrada();
        System.assertEquals('Prospect', conta.Type);
    }
}