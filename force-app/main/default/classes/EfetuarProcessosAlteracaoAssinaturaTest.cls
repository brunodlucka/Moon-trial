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
        opt.CiclosDePagamento__c = 12;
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
        System.debug('flaviolog ==> op ' + op.id);
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        quote.SBQQ__Opportunity2__c = op.Id;
        update quote;
        System.debug('flaviolog ==> ' + quote.SBQQ__Opportunity2__r.id);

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
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Opportunity opp = [SELECT Id, stagename FROM Opportunity WHERE AccountId = :conta.Id];
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update opp;

        criarMocksDeSucesso();
        montarCenarioParaAntecipacaoDeRenovacao(conta);

        Opportunity oppAntecipacao = obterOportunidadeDaAntecipacaoRenovacao();

        SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Opportunity2__c =: oppAntecipacao.Id];
        SBQQ__QuoteLine__c quoteLine = obterLinhaDeCotacao(quote.Id);

        Pricebook2 catalogoRenovacao = new Pricebook2();
        catalogoRenovacao.Name = 'Renovação';
        catalogoRenovacao.IsActive = true;
        insert catalogoRenovacao;

        Product2 basico = [SELECT Id FROM Product2 WHERE IdVindi__c = '172758'];
        PricebookEntry entradaRenovacao = TestUtils.criarPricebookEntry(catalogoRenovacao.Id, basico, 310.90);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contrato = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoRenovacao.Id, quote.Id, oppAntecipacao.Id);
        contrato.SBQQ__Opportunity__c = oppAntecipacao.Id;
        contrato.SBQQ__Quote__c = quote.Id;

        Test.startTest();
        Test.enableChangeDataCapture();
        insert contrato;
        Test.getEventBus().deliver();
        Test.stopTest();

        oppAntecipacao = obterOportunidadeDaAntecipacaoRenovacao();
        quote = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Opportunity2__c =: oppAntecipacao.Id];
        quoteLine = obterLinhaDeCotacao(quote.Id);
        Contract contratoNovo = [SELECT Id, Id_Assinatura_SAP__C FROM Contract WHERE Id =: contrato.Id LIMIT 1];
        SBQQ__Subscription__c assinaturaAntecipada = obterAssinaturaAntecipada(oppAntecipacao.Assinatura_para_Antecipacao_de_Renovacao__c);
        Contract contratoAntigo = obterContratoAntigo(assinaturaAntecipada.SBQQ__Contract__c);

        Assert.areEqual(SubscriptionPickListsValues.ONETIME, assinaturaAntecipada.SBQQ__ProductSubscriptionType__c);
        Assert.areEqual(SubscriptionPickListsValues.ONETIME, assinaturaAntecipada.SBQQ__SubscriptionType__c);
        Assert.areEqual(0, assinaturaAntecipada.SBQQ__RenewalQuantity__c);

        Assert.isFalse(contratoAntigo.SBQQ__PreserveBundleStructureUponRenewals__c);

        System.assertEquals('5015660', quoteLine.DocEntry__c);
        System.assertEquals('4319244', quoteLine.DocNum__c);
        System.assertEquals('7245385', quoteLine.TransNum__c);
        System.assert(quoteLine.IdVindiItemAssinatura__c == '813381');
        System.assertEquals('620783', contratoNovo.ID_Assinatura_SAP__c);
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

    // métodos auxiliares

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

    private static void montarCenarioParaAntecipacaoDeRenovacao(Account conta) {
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();

        Opportunity oppAntecipacao = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, false);
        oppAntecipacao.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;
        insert oppAntecipacao;

        System.debug(oppAntecipacao);

        SBQQ__Quote__c quote = TestUtils.criarCotacao(oppAntecipacao, FORMA_DE_PAGAMENTO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        basico.IdVindi__c = '172758';
        insert basico;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        insert entradaPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaPadrao, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, oppAntecipacao.Id);
        contratoFilho.StartDate = Date.today();
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;
        
        oppAntecipacao.Assinatura_para_Antecipacao_de_Renovacao__c = assBasico.Id;
        update oppAntecipacao;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    private static Opportunity obterOportunidadeDaAntecipacaoRenovacao() {
        return [SELECT Id,
                        Name,
                        StageName,
                        Tipo_da_Oportunidade__c,
                        Assinatura_para_Antecipacao_de_Renovacao__c
                    FROM Opportunity 
                    WHERE Tipo_da_Oportunidade__c =: OpportunityPickListsValues.ANTECIPACAO_RENOVACAO 
                    LIMIT 1];
    }

    private static SBQQ__Subscription__c obterAssinaturaAntecipada(Id assinaturaId) {
        return [SELECT Id, 
                        SBQQ__Contract__c,
                        SBQQ__ProductSubscriptionType__c, 
                        SBQQ__SubscriptionType__c, 
                        SBQQ__RenewalQuantity__c, 
                        SBQQ__RenewedDate__c 
                FROM SBQQ__Subscription__c 
                WHERE Id =: assinaturaId LIMIT 1];
    }

    private static Contract obterContratoAntigo(Id contratoId) {
        return [SELECT Id, SBQQ__PreserveBundleStructureUponRenewals__c FROM Contract WHERE Id =: contratoId LIMIT 1];
    }

    private static SBQQ__QuoteLine__c obterLinhaDeCotacao(Id quoteId) {
        return [SELECT Id, 
                        DocEntry__c, 
                        DocNum__c, 
                        TransNum__c, 
                        IdVindiItemAssinatura__c, 
                        IdVindiItemAssinaturaDesconto__c 
                FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteId];
    }

}