@isTest
public class CalculadoraReducaoAssinaturaUseCaseTest {
    
    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry book = TestUtils.criarPricebookEntry(catalogoPadraoId, produto, 300.90);
        insert book;

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(quote, produto, book, 7);
        insert linhaCotacao;

        assinatura.SBQQ__QuoteLine__c = linhaCotacao.Id;
        assinatura.SBQQ__OriginalQuoteLine__c = linhaCotacao.Id;
        update assinatura;

        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, 400);
        insert carta;

        ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c imVp1 = factoryItem.definirItemValoresPagos(500, 1, 10, 200);
        imVp1.CartaDeCredito__c = carta.Id;
        insert imVp1;
        Item_de_manutencao__c imVp2 = factoryItem.definirItemValoresPagos(1000, 2, 9, 200);
        imVp2.CartaDeCredito__c = carta.Id;
        insert imVp2;


        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        empresa.Valor__c = '0.3';
        insert empresa; 

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveCalcularReducaoComSucessoTest() {
        mockServices();

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        AssinaturaVindiCallout.ProductItem productItem = new AssinaturaVindiCallout.ProductItem();
        productItem.id = 813333;
        productItem.uses = 2;
        productItem.cycles = 12;
        productItem.discounts = new List<AssinaturaVindiCallout.Discount>();
        
        AssinaturaVindiCallout.PricingSchema pricingSchema = new AssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = 50;
        productItem.pricing_schema = pricingSchema;

        CalculadoraValoresAssinaturaUseCase.Resultado calcResult;

        Test.startTest();
        try {
            calcResult = new CalculadoraReducaoAssinaturaUseCase(assinatura, 2, productItem).calcular();
        } catch (Exception ex) {
            System.debug('Exception >>>>>>> ');
            System.debug(ex.getMessage());
            System.debug(ex.getStackTraceString());
        }
        Test.stopTest();

        System.assert(calcResult.novaMensalidade > 0);
    }

    private static void mockServices() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockGetBillsPaid = new StaticResourceCalloutMock();
        mockGetBillsPaid.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857+AND+created_at%3E='+Datetime.now().format('dd/MM/yyyy')+'&per_page=50', mockGetBillsPaid);

        StaticResourceCalloutMock mockGetBillsOpen = new StaticResourceCalloutMock();
        mockGetBillsOpen.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id=1260087+AND+status!=paid+AND+status!=canceled&per_page=50', mockGetBillsOpen);


        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }
}