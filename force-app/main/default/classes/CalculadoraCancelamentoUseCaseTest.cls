@isTest
public class CalculadoraCancelamentoUseCaseTest {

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
    public static void deveDevolverCalculadoraCancelamentoModelPreenchidaComSaldoFinalDiferenteDeZeroTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockFaturasPagas = new StaticResourceCalloutMock();
        mockFaturasPagas.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mockFaturasPagas);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Log log = new Log();

        CalculadoraCancelamentoModel model = new CalculadoraCancelamentoModel();
        model.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        List<CalculadoraCancelamentoModel> listModel = new List<CalculadoraCancelamentoModel> { model };

        Map<Id, Integer> mapAssinaturasCiclos = new Map<Id, Integer>();
        mapAssinaturasCiclos.put(model.assinatura.Id, 12);

        Account conta = [SELECT Id, Id_Assinatura_Vindi__c FROM Account LIMIT 1];
        String assinaturaVindiId = conta.Id_Assinatura_Vindi__c;

        Test.startTest();
        CalculadoraValoresAssinaturaUseCase useCase = new CalculadoraCancelamentoUseCase(log, listModel, mapAssinaturasCiclos, false, assinaturaVindiId);
        useCase.calcularCancelamento();
        Test.stopTest();

        System.assert(listModel[0]?.saldoFinal != null);
        System.assert(listModel[0].saldoFinal != 0);
    }
}