@IsTest
public  class IntegrarAssinaturaParcelaoControllerTest {
  
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;
    public static final Decimal PRECO = 30.0;
    public static final String ID_INEXISTENTE = 'a1c05000000qAZlAAM';

    
    @testSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Id catalogoId = Test.getStandardPricebookId();
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Opportunity op = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(op, FORMA_DE_PAGAMENTO, true);
      
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
      
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, PRECO);
        insert pbe;
      
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        insert quoteLine;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoId,cotacao.Id,op.Id);

    }

    @isTest
    static void chamarAPISucesso() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'AdicionarDiarias';
        request.Endpoint__c = '/services/apexrest/v1/integrar-assinatura-parcelao';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ObterTokenOrg';
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/token';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        request.Username__c = 'username';
        request.Password__c = 'password';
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
     
        Request_Parameters__c request4 = new Request_Parameters__c ();
        request4.Name = 'ConsultaItensAssinaturaSAP';
        request4.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/items';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'GET';
        request4.TimeOut__c = 20000;
        requests.add(request4);


        Request_Parameters__c request5 = new Request_Parameters__c ();
        request5.Name = 'CriarAssinaturaSAP';
        request5.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements';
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
        
        insert requests;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockProductItems = new StaticResourceCalloutMock();
        mockProductItems.setStaticResource('GetSAPProductItemsResourceSucess');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/items?$select=ItemCode,ItemName,Properties1&$filter=Properties1+eq+\'Y\'', mockProductItems);

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);
        
        StaticResourceCalloutMock adicionarDiarias = new StaticResourceCalloutMock();
        adicionarDiarias.setStatusCode(200);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/integrar-assinatura-parcelao', adicionarDiarias);
     
        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);
     
        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('PostAssinaturaSAPResource');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements', mockAssinatura);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Contract contrato = [SELECT ID FROM Contract LIMIT 1];
        Test.startTest();
       
<<<<<<< HEAD
        IntegrarAssinaturaParcelaoController.adicionar(contrato.Id);
=======
        String retorno = IntegrarAssinaturaParcelaoController.adicionar(contrato.Id);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Test.stopTest();
        
        SBQQ__QuoteLine__c linha = TestUtils.obterPrimeiraQuoteLineEncontrada();
        Assert.isNotNull(linha.DocEntry__c);
        Assert.isNotNull(linha.DocNum__c);
        Assert.isNotNull(linha.TransNum__c);
    }    
<<<<<<< HEAD
}


=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
