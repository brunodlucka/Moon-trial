@isTest
public class FinalizarMigracaoPlanoUseCaseTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 150);
        insert entradaPadrao;

        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        insert completo;

        PricebookEntry entradaPadrao2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), completo, 300);
        insert entradaPadrao2;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, false);
        quote.SBQQ__Type__c = QuotePickListsValues.MIGRACAO;
        insert quote;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaPadrao, 7);
        insert linhaBasico;

        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, entradaPadrao2, 5);
        insert linhaCompleto;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        contratoFilho.ID_Assinatura_SAP__c = '999999';
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        assCompleto.DiariasNaoUtilizadas__c = 5;
        insert assCompleto;

        List<Asset> ativos = new List<Asset>();

        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));

        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));

        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'InativarProdutoNaAssinaturaVindi';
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
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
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
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveFinalizarMigracaoPlanoComSucessoTest() {
        mockServices();

        List<SBQQ__Subscription__c> assinaturas = obterAssinaturas();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        MigracaoPlanoVindi__b itemPreviewVindi = new MigracaoPlanoVindi__b(
            Assinatura__c = assinaturas[0].Id,
            ProductItemId__c = '123123',
            DescontoItemId__c = '321321',
            CiclosUtilizados__c = 1,
            Ciclos__c = 12,
            ValorDescontoRestante__c = 30,
            ValorProductItem__c = 200
        );

        FinalizarMigracaoPlanoUseCase.FinalizarMigracaoPlano useCase = new FinalizarMigracaoPlanoUseCase.FinalizarMigracaoPlano(assinaturas[0].Id, assinaturas[1].Id, caso.Id);
        useCase.itensMigracaoVindi = new List<MigracaoPlanoVindi__b> { itemPreviewVindi };

        Test.startTest();
        useCase.executar();
        Test.stopTest();

        SBQQ__QuoteLine__c linhaCotacaoNova = [SELECT Id FROM SBQQ__QuoteLine__c WHERE IdVindiItemAssinatura__c != null AND DocEntry__c != null LIMIT 1];

        Assert.isNotNull(linhaCotacaoNova);
    }

    private static void mockServices() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockPutProductVindi = new StaticResourceCalloutMock();
        mockPutProductVindi.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/123123', mockPutProductVindi);

        StaticResourceCalloutMock mockPostProductVindi = new StaticResourceCalloutMock();
        mockPostProductVindi.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mockPostProductVindi);
        
        StaticResourceCalloutMock mockPostDiscountVindi = new StaticResourceCalloutMock();
        mockPostDiscountVindi.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mockPostDiscountVindi);

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);

        StaticResourceCalloutMock mockParcelao = new StaticResourceCalloutMock();
        mockParcelao.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcelao);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }

    private static List<SBQQ__Subscription__c> obterAssinaturas() {
        return [SELECT  Id,
                        Name,
                        SBQQ__Account__c,
                        SBQQ__Contract__c,
                        SBQQ__RenewedDate__c,
                        SBQQ__Product__c,
                        SBQQ__ProductName__c,
                        SBQQ__StartDate__c,
                        SBQQ__EndDate__c,
                        SBQQ__SubscriptionEndDate__c,
                        SBQQ__SubscriptionStartDate__c,
                        SBQQ__Quantity__c,
                		SBQQ__RenewalQuantity__c,
                		CreatedDate,
                		UnitPrice_SAP__c,
                        Valor_Total_Bruto_da_Assinatura__c,
                		Valor_Total_Liquido_da_Assinatura__c,
                		SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                 		SBQQ__Product__r.Categoria_SAP__c,
                        SBQQ__Product__r.Control_Account__c,
                        SBQQ__Product__r.IdSAP__c,
                        Status__c,
                		Multa__c,
                        SBQQ__ListPrice__c,
                        SBQQ__NetPrice__c,
                        DiariasNaoUtilizadas__c,
                        DiariasUtilizadas__c,
                        SBQQ__SpecialPrice__c,
                        SBQQ__RegularPrice__c,
                        SBQQ__CustomerPrice__c,
                		SBQQ__SubscriptionType__c,
                        SBQQ__AdditionalDiscountAmount__c,
                        SBQQ__Product__r.IdVindi__c,
                        Motivo_do_cancelamento__c,
                        SBQQ__Account__r.Id_Assinatura_Vindi__c,
                        SBQQ__Account__r.Id_SAP__c,
                        SBQQ__Account__r.Id_Vindi__c,
                		SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c,
                        SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c,
                        SBQQ__QuoteLine__r.SBQQ__NetTotal__c,
                		Valor_do_desconto_por_diaria__c,
                        Id_Multa_Vindi__c,
                        SBQQ__Discount__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_criados_Vindi__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_passado_Legado__c,
                        SBQQ__OriginalQuoteLine__r.Ciclos_totais_Legado__c,
                        SBQQ__Contract__r.Meses_de_congelamento__c,
                        SBQQ__Contract__r.Data_do_ultimo_vencimento__c,
                        SBQQ__Contract__r.ID_Assinatura_SAP__c,
                        SBQQ__Contract__r.ContractNumber,
                        SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,
                        SBQQ__ProductSubscriptionType__c,
                        (
                            SELECT Id, Status, Resgate__c, Valor_de_resgate__c
                            FROM SBQQ__CoveredAssets__r
                            WHERE Status IN ('Reservado', 'Em conversão')
                        )
                FROM SBQQ__Subscription__c ORDER BY Name];
    }
}