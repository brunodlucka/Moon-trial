@isTest
public class AprovarIsencaoMultaReducaoUseCaseTest {
    @TestSetup
    static void makeData() {
        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Assinatura_Flow__c = true;
        triggerFlow.Caso_Trigger__c = true;
        insert triggerFlow;

        Account acc = TestUtils.criarConta(false);
        acc.Id_Vindi__c = '1270757';
        insert acc;

        Contact c = TestUtils.criarContato(acc, true);

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0009';
        insert assunto;
        
        Case caso = TestUtils.criarCaso(false, acc, c, assunto);
        caso.Status = CasePickListsValues.AGUARDANDO_APROVACAO;
        caso.RecordTypeId = CasoTipoDeRegistro.REDUCAO;
        insert caso;

        Product2 produtoMulta = TestUtils.criarProdutoMulta();
        insert produtoMulta;

        Product2 produtoTaxaAdm = TestUtils.criarProdutoTaxaAdministrativo();
        insert produtoTaxaAdm;

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(standardPricebook.Id, produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        linha.IdVindiItemAssinatura__c = '799523';
        linha.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(acc, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, acc, contratoPai, standardPricebook.Id, quote.Id);
        contratoFilho.ID_Assinatura_SAP__c = '999999';
        contratoFilho.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        insert contratoFilho;
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, acc, produto, contratoFilho, linha);
        assinatura.SBQQ__OriginalQuoteLine__c = linha.Id;
        update assinatura;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaProductItemAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/{id}/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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
        request.name = 'ConsultaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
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

        insert requests;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        empresa.Valor__c = '0.3';
        insert empresa;   
    }

    @isTest
    public static void deveRealizarReducaoDeDiariasDeFromAssincronaPeloProcessoDeAprovacaoTest() {
        Case caso = [SELECT Id FROM Case LIMIT 1];
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        criarMocks(assinatura);

        /* executa a controller para atualizar as informações do caso e os ativos para em processamento */
        SalvarDadosReducaoDiariasController.FlowInputs input = new SalvarDadosReducaoDiariasController.FlowInputs();
        input.assinaturaId = assinatura.Id;
        input.casoId = caso.Id;
        input.diariasAlteradas = 3;
        input.motivoIsencaoMultaNaoCompensatoria = 'Cliente manteve outra assinatura ativa';
        input.multaNaoCompensatoria = 100;
        input.tipoReducao = 'Permanente';
        SalvarDadosReducaoDiariasController.salvar(new List<SalvarDadosReducaoDiariasController.FlowInputs> { input });
        
        Case casoReducao = TestUtils.obterPrimeiroCasoEncontrado();
        casoReducao.IsentarMulta__c = true;
        casoReducao.Status = CasePickListsValues.FINALIZADO;

        Test.startTest();
        update casoReducao; // chamar a trigger do caso > AprovarIsencaoMultaReducaoUseCase
        Test.stopTest();

        List<SBQQ__Quote__c> cotacoesCriadas = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c = 'Redução'];
        List<Asset> ativosCancelados = [SELECT Id FROM Asset WHERE Status =: AssetPickListsValues.CANCELADO_POR_REDUCAO];
        
        Assert.isNotNull(cotacoesCriadas);
        Assert.areEqual(1, cotacoesCriadas.size());
        Assert.areEqual(3, ativosCancelados.size());
    }

    @isTest
    public static void deveRealizarRollbackQuandoHouverErroNaReducaoDeDiariasOriundaDeAprovacaoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = null;
        update conta;

        Case caso = [SELECT Id FROM Case LIMIT 1];
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        criarMocks(assinatura);

        /* executa a controller para atualizar as informações do caso e os ativos para em processamento */
        SalvarDadosReducaoDiariasController.FlowInputs input = new SalvarDadosReducaoDiariasController.FlowInputs();
        input.assinaturaId = assinatura.Id;
        input.casoId = caso.Id;
        input.diariasAlteradas = 3;
        input.motivoIsencaoMultaNaoCompensatoria = 'Cliente manteve outra assinatura ativa';
        input.multaNaoCompensatoria = 100;
        input.tipoReducao = 'Permanente';
        SalvarDadosReducaoDiariasController.salvar(new List<SalvarDadosReducaoDiariasController.FlowInputs> { input });

        Case casoReducao = TestUtils.obterPrimeiroCasoEncontrado();
        casoReducao.IsentarMulta__c = true;
        casoReducao.Status = CasePickListsValues.FINALIZADO;

        List<Asset> ativosAntesDoRollback = [SELECT Id FROM Asset WHERE Status =: AssetPickListsValues.EM_PROCESSAMENTO];
        Assert.areEqual(3, ativosAntesDoRollback.size());

        Test.startTest();
        update casoReducao; // chamar a trigger do caso > AprovarIsencaoMultaReducaoUseCase
        Test.stopTest();

        List<Asset> ativosDepoisDoRollback = [SELECT Id FROM Asset WHERE Status =: AssetPickListsValues.EM_PROCESSAMENTO];
        Assert.areEqual(0, ativosDepoisDoRollback.size());
    }

    private static void criarMocks(SBQQ__Subscription__c sub) {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
		
        StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
        mock1.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/799523', mock1);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mock2);

        StaticResourceCalloutMock mock3 = new StaticResourceCalloutMock();
        mock3.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock3);
		
        StaticResourceCalloutMock mock4 = new StaticResourceCalloutMock();
        mock4.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock4);
        
        StaticResourceCalloutMock mock5 = new StaticResourceCalloutMock();
        mock5.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mock5);
        
        StaticResourceCalloutMock mock6 = new StaticResourceCalloutMock();
        mock6.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mock6);

        StaticResourceCalloutMock mock7 = new StaticResourceCalloutMock();
        mock7.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mock7);
        
        StaticResourceCalloutMock mock8 = new StaticResourceCalloutMock();
        mock8.setStaticResource('GetBillsReducaoDiariasResource');
        String data = sub.CreatedDate.format('dd/MM/yyyy');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id=1270757+AND+status!=paid+AND+status!=canceled&per_page=50', mock8);
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857+AND+created_at%3E='+data+'&per_page=50', mock8);

        StaticResourceCalloutMock mock9 = new StaticResourceCalloutMock();
        mock9.setStaticResource('GetBillsResource');
        mock9.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=customer_id=1260087+AND+status!=paid+AND+status!=canceled&sort_by=due_at&sort_order=asc', mock9);

        StaticResourceCalloutMock mock10 = new StaticResourceCalloutMock();
        mock10.setStaticResource('GetProductItemSubscriptionResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+sub.SBQQ__Account__r.Id_Assinatura_Vindi__c+'/product_items?per_page=50', mock10);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }
}