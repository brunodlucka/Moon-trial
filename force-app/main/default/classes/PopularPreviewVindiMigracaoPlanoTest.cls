@isTest
public class PopularPreviewVindiMigracaoPlanoTest {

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
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaPadrao, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        Resgate__c resgateReserva = new Resgate__c();
        insert resgateReserva;

        Resgate__c resgateConversao = new Resgate__c();
        insert resgateConversao;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));

        ativos[0].Resgate__c = resgateReserva.Id;
        ativos[0].Status = 'Reservado';
        ativos[0].Valor_de_resgate__c = 100;

        ativos[1].Resgate__c = resgateConversao.Id;
        ativos[1].Status = 'Em conversão';
        ativos[1].Valor_de_resgate__c = 100;

        insert ativos;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItensAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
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

        insert requests;
    }

    @isTest
    public static void deveExecutarPopulatePreviewVindiComSucessoTest() {
        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();

        MultiHttpCalloutMock multiMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockItem = new StaticResourceCalloutMock();
        mockItem.setStatusCode(200);
        mockItem.setStaticResource('GetProductItemsResource');
        multiMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items', mockItem);

        StaticResourceCalloutMock mockBills = new StaticResourceCalloutMock();
        mockBills.setStaticResource('GetBillsResource');
        mockBills.setStatusCode(200);
        multiMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mockBills);

        Test.setMock(HttpCalloutMock.class, multiMock);

        Test.startTest();
        new PopularPreviewVindiMigracaoPlano.PreviewVindiMigracaoPlano(sub.Id, '799524', '799524').executar();
        Test.stopTest();

        List<Log__c> logs = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.debug(logs);
        
        System.assert(logs.isEmpty());
    }
}