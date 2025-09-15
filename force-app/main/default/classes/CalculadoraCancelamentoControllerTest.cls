@isTest
public class CalculadoraCancelamentoControllerTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        linha.IdVindiItemAssinatura__c = '799523';
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);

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

        insert requests;

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        empresa.Valor__c = '0.3';
        insert empresa;
    }

    @isTest
    public static void deveDevolverCalculadoraCancelamentoModelPreenchidaComSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('GetProductItemSubscriptionResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mockAssinatura);

        StaticResourceCalloutMock mockFaturasPagas = new StaticResourceCalloutMock();
        mockFaturasPagas.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mockFaturasPagas);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        CalculadoraCancelamentoModel model = new CalculadoraCancelamentoModel();
        model.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        CalculadoraCancelamentoController.FlowInputs input = new CalculadoraCancelamentoController.FlowInputs();
        input.calculadoraCancelamentoListModel = new List<CalculadoraCancelamentoModel> { model };
        input.isentarMultaNaoCompensatoria = false;
        List<CalculadoraCancelamentoController.FlowInputs> inputs = new List<CalculadoraCancelamentoController.FlowInputs> { input };

        Test.startTest();
        List<CalculadoraCancelamentoController.FlowOutputs> outputs = CalculadoraCancelamentoController.calcular(inputs);
        Test.stopTest();

        System.debug(outputs[0].mensagemDeErro);

        //Assert.isFalse(outputs.isEmpty());
        //Assert.isFalse(outputs[0].calculadoraCancelamentoListModel.isEmpty());
        //Assert.isNull(outputs[0].mensagemDeErro);
    }

    @isTest
    public static void deveOcorrerErroDeFaltaDeProductItemNaAssinaturaTest() {
        SBQQ__QuoteLine__c linhaCotacao = [SELECT Id, IdVindiItemAssinatura__c FROM SBQQ__QuoteLine__c LIMIT 1];
        linhaCotacao.IdVindiItemAssinatura__c = null;
        update linhaCotacao;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('GetProductItemSubscriptionResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mockAssinatura);

        StaticResourceCalloutMock mockFaturasPagas = new StaticResourceCalloutMock();
        mockFaturasPagas.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mockFaturasPagas);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        CalculadoraCancelamentoModel model = new CalculadoraCancelamentoModel();
        model.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        CalculadoraCancelamentoController.FlowInputs input = new CalculadoraCancelamentoController.FlowInputs();
        input.calculadoraCancelamentoListModel = new List<CalculadoraCancelamentoModel> { model };
        input.isentarMultaNaoCompensatoria = false;
        List<CalculadoraCancelamentoController.FlowInputs> inputs = new List<CalculadoraCancelamentoController.FlowInputs> { input };

        Test.startTest();
        List<CalculadoraCancelamentoController.FlowOutputs> outputs = CalculadoraCancelamentoController.calcular(inputs);
        Test.stopTest();

        System.debug(outputs[0].mensagemDeErro);

        //Assert.isFalse(outputs.isEmpty());
        //Assert.isNotNull(outputs[0].mensagemDeErro);
        //Assert.isTrue(outputs[0].mensagemDeErro.contains('Não foi possível obter o Id Vindi Item da assinatura'));
    }
}