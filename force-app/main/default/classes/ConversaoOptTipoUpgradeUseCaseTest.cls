@isTest
public class ConversaoOptTipoUpgradeUseCaseTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void makeData(){
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Assinatura_Flow__c = true;
        tf.Contrato_Flow__c = false;
        tf.Resgate_de_Credito_Trigger__c = true;
        tf.Carta_de_Credito_Trigger__c = true;
        insert tf;

        User currentUser = [SELECT Id, Ignorar_regras_de_validacao__c FROM User WHERE Id = :UserInfo.getUserId()];
        currentUser.Ignorar_regras_de_validacao__c = true;
        update currentUser;

        System.runAs(currentUser) {
            Account conta = TestUtils.criarConta(false);
            conta.Id_Assinatura_Vindi__c = '1234';
            conta.Type = AccountPickListsValues.CLIENTE;
            insert conta;
    
            Contact contato = TestUtils.criarContato(conta, true);
    
            Entitlement direito = testUtils.criarDireito(true, conta);
            Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
            Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    
            Opportunity oportunidadeAntiga = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, true);
            oportunidadeAntiga.Name = 'Opt antiga';
            SBQQ__Quote__c cotacaoAntiga = TestUtils.criarCotacao(oportunidadeAntiga, FORMA_DE_PAGAMENTO, true);
    
            Opportunity oportunidadeUpgrade = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, false);
            oportunidadeUpgrade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;
            oportunidadeUpgrade.Caso_de_Upgrade__c = caso.Id;
            insert oportunidadeUpgrade;
    
            SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidadeUpgrade, FORMA_DE_PAGAMENTO, true);
            Product2 produto = TestUtils.criarProdutoCompletoDuplo();
            insert produto;
            PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 361.68);
            insert pbe;
            SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
            quoteLine.SBQQ__Number__c = 1;
            quoteLine.SBQQ__DefaultSubscriptionTerm__c = 8;
            insert quoteLine;
            SBQQ__QuoteLine__c quoteLineAtualNovo = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
            quoteLineAtualNovo.SBQQ__Number__c = 2;
            quoteLineAtualNovo.SBQQ__DefaultSubscriptionTerm__c = 12;
            insert quoteLineAtualNovo;
    
            Product2 produtoAtual = TestUtils.criarProdutoBasicoDuplo();
            produtoAtual.IdVindi__c = '172758';
            insert produtoAtual;
            
            PricebookEntry pbeAntigo = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoAtual, 361.68);
            insert pbeAntigo;
            SBQQ__QuoteLine__c quoteLineAntigo = TestUtils.criarLinhaDeCotacao(cotacaoAntiga, produtoAtual, pbeAntigo, DIARIAS);
            quoteLineAntigo.SBQQ__DefaultSubscriptionTerm__c = 12;
            quoteLineAntigo.IdVindiItemAssinatura__c = '799523';
            quoteLineAntigo.SBQQ__Number__c = 2;
            insert quoteLineAntigo;
    
            Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
            insert pricebook;
    
            Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
            Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, pricebook.Id);
            contratoFilho.Id_Assinatura_SAP__c =  '999999';
            insert contratoFilho;
    
            SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoAtual, contratoFilho);
            assinaturaAtual.SBQQ__QuoteLine__c = quoteLineAntigo.Id;
            assinaturaAtual.SBQQ__OriginalQuoteLine__c = quoteLineAntigo.Id;
            assinaturaAtual.DiariasUtilizadas__c = 0;
            insert assinaturaAtual;
    
            oportunidadeUpgrade.Assinatura_para_Upgrade__c = assinaturaAtual.Id;
            update oportunidadeUpgrade;
        }      
       

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        
		Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'ConsultaProductItemAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/{id}/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AtualizarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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
        request.name = 'ConsultaAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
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
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

<<<<<<< HEAD
=======
        request = new Request_Parameters__c ();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        insert requests;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        empresa.Valor__c = '0.3';
        insert empresa;         
    }
    @isTest
    static void funcionamentoRealizarUpgradeTeste(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
		SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock getAssinaturaMock = new StaticResourceCalloutMock();
        getAssinaturaMock.setStaticResource('GetProductItemSubscriptionResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/1234/product_items?per_page=50', getAssinaturaMock);
        
        StaticResourceCalloutMock getFaturaMock = new StaticResourceCalloutMock();
        getFaturaMock.setStaticResource('GetBillsResource');        
        String data = assinatura.CreatedDate.format('dd/MM/yyyy');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=1234+AND+created_at%3E='+data+'&per_page=50', getFaturaMock);
        
        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource'); 
        StaticResourceCalloutMock putProductItemsMock = new StaticResourceCalloutMock();
        putProductItemsMock.setStaticResource('PutProductItemsResource');
        StaticResourceCalloutMock postProductItemsMock = new StaticResourceCalloutMock();
        postProductItemsMock.setStaticResource('PostProductItemsResource');
        StaticResourceCalloutMock postDiscountMock = new StaticResourceCalloutMock();
        postDiscountMock.setStaticResource('PostDiscountResource');
        StaticResourceCalloutMock getAssinaturaSAPMock = new StaticResourceCalloutMock();
        getAssinaturaSAPMock.setStaticResource('GetAssinaturaSapResource');
        StaticResourceCalloutMock LoginSAPMock = new StaticResourceCalloutMock();
        LoginSAPMock.setStaticResource('LoginSapSucesso');

        StaticResourceCalloutMock mockConsultarTodasAsFaturasPorAssinatura = new StaticResourceCalloutMock();
        mockConsultarTodasAsFaturasPorAssinatura.setStaticResource('GetConsultarTodasAsFaturasPorAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=subscription_id=1234+AND+status!=canceled&per_page=50', mockConsultarTodasAsFaturasPorAssinatura);

        StaticResourceCalloutMock mockObterPeriodosFuturos = new StaticResourceCalloutMock();
        mockObterPeriodosFuturos.setStaticResource('GetObterPeriodosFuturosResource');
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A1234+AND+start_at%3E%3D2026-09-01', mockObterPeriodosFuturos);

        StaticResourceCalloutMock mockObterUsosPorPeriodoResource = new StaticResourceCalloutMock();
        mockObterUsosPorPeriodoResource.setStaticResource('GetObterUsosPorPeriodoResource');
        multiStaticMock.addRequestMock('callout:Vindi/periods/20097797/usages', mockObterUsosPorPeriodoResource);
        
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', getAssinaturaSAPMock);
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', LoginSAPMock);
        multiStaticMock.addRequestMock('callout:Vindi/product_items/799523', putProductItemsMock);
        multiStaticMock.addRequestMock('callout:Vindi/product_items', postProductItemsMock);
        multiStaticMock.addRequestMock('callout:Vindi/discounts', postDiscountMock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Opportunity oportunidadeUpgrade = [SELECT Id, StageName FROM Opportunity WHERE Tipo_da_Oportunidade__c =: OpportunityPickListsValues.UPGRADE_PLANO];
        Test.startTest();
        oportunidadeUpgrade.StageName = OpportunityPickListsValues.FECHADOGANHO;
        oportunidadeUpgrade.Origem_da_Oportunidade__c = OpportunityPickListsValues.COMUNIDADE;
        update oportunidadeUpgrade;
        Test.stopTest();

        Test.getEventBus().deliver();
        
        List<Log__c> log = [SELECT Excecao__c From Log__c];
        List<Carta_de_Credito__c> cartasDeCredito = [SELECT ID, Conta__c FROM Carta_de_Credito__c ];
        List<Resgate__c> resgates = [SELECT ID FROM Resgate__c];
        List<Resgate_de_Credito__c> resgatesDeCredito = [SELECT ID FROM Resgate_de_Credito__c];
<<<<<<< HEAD
        System.debug('Log:' + log);
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        System.assertEquals(1,cartasDeCredito.size());
        System.assertEquals(1,resgates.size());
    }

    @isTest
    public static void deveFalharConversaoDeOportunidadeDoTipoUpgradeTest() {
        Opportunity oportunidadeUpgrade = [SELECT Id, StageName, Origem_da_Oportunidade__c FROM Opportunity WHERE Tipo_da_Oportunidade__c =: OpportunityPickListsValues.UPGRADE_PLANO];
        Test.startTest();
        oportunidadeUpgrade.StageName = OpportunityPickListsValues.FECHADOGANHO;
        oportunidadeUpgrade.Origem_da_Oportunidade__c = OpportunityPickListsValues.COMUNIDADE;
        update oportunidadeUpgrade;
        Test.stopTest();

        oportunidadeUpgrade = [SELECT Id, StageName FROM Opportunity WHERE Tipo_da_Oportunidade__c =: OpportunityPickListsValues.UPGRADE_PLANO];
        System.assertEquals(oportunidadeUpgrade.StageName, OpportunityPickListsValues.FECHADOPERDIDO);
    }
}