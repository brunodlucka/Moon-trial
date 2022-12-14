/**
 * @Author: Bruno Pereira
 * @Descrição: 
 * @Data:29/09/2021
 */

@isTest
public class EfetuarProcessosAlteracaoAssinaturaTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void criarDados() {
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
    }

    @isTest
    static void adicionarDiariasDentroDoLimiteTest() {
        criarMocksDeSucesso();

        Id catalogoId = Test.getStandardPricebookId();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contrato = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoId);
        contrato.SBQQ__Opportunity__c = op.Id;
        contrato.SBQQ__Quote__c = quote.Id;

        Test.startTest();
        Test.enableChangeDataCapture();
        insert contrato;
        Test.getEventBus().deliver();
        Test.stopTest();
   
        Contract contratoAtualizado = [SELECT Id, Id_Assinatura_SAP__C FROM Contract LIMIT 1];        
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        
        System.assertEquals('5015660', quoteLine.DocEntry__c);
        System.assertEquals('4319244', quoteLine.DocNum__c);
        System.assertEquals('7245385', quoteLine.TransNum__c);     
        System.assert(quoteLine.IdVindiItemAssinatura__c == '813381');
        System.assert(quoteLine.IdVindiItemAssinaturaDesconto__c == '73563');
        System.assertEquals('620783', contratoAtualizado.ID_Assinatura_SAP__c);
    }

    @isTest
    static void antecipacaoDeRenovacaoDentroDoLimiteTest() {
        criarMocksDeSucesso();

        Id catalogoId = Test.getStandardPricebookId();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        op.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;
        update op;
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contrato = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoId);
        contrato.SBQQ__Opportunity__c = op.Id;
        contrato.SBQQ__Quote__c = quote.Id;

        Test.startTest();
        Test.enableChangeDataCapture();
        insert contrato;
        Test.getEventBus().deliver();
        Test.stopTest();
   
        Contract contratoAtualizado = [SELECT Id, Id_Assinatura_SAP__C FROM Contract LIMIT 1];        
        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        
        System.assertEquals('5015660', quoteLine.DocEntry__c);
        System.assertEquals('4319244', quoteLine.DocNum__c);
        System.assertEquals('7245385', quoteLine.TransNum__c);     
        System.assert(quoteLine.IdVindiItemAssinatura__c == '813381');
        System.assert(quoteLine.IdVindiItemAssinaturaDesconto__c == '73563');
        System.assertEquals('620783', contratoAtualizado.ID_Assinatura_SAP__c);
    }

    @isTest
    static void flowAdicionarDiariasDentroDoLimiteTest_FAIL() {
    	MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock addProdutos = new StaticResourceCalloutMock();
        addProdutos.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/product_items', addProdutos);

        StaticResourceCalloutMock addDescontos = new StaticResourceCalloutMock();
        addDescontos.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/discounts', addDescontos);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);     

        Id catalogoId = Test.getStandardPricebookId();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contrato = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoId);
        contrato.SBQQ__Opportunity__c = op.Id;

        Test.startTest();
        Test.enableChangeDataCapture();
        insert contrato;
        Test.getEventBus().deliver();
        Test.stopTest();

        List<Log__c> logs = [SELECT ID FROM Log__c];
        System.assert(logs.size()>0);
    }

    private static void criarMocksDeSucesso() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock addProdutos = new StaticResourceCalloutMock();
        addProdutos.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/product_items', addProdutos);

        StaticResourceCalloutMock addDescontos = new StaticResourceCalloutMock();
        addDescontos.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('https://sandbox-app.vindi.com.br/api/v1/discounts', addDescontos);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceSucess');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=Properties1+eq+\'Y\'', mockProductItems);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }

}