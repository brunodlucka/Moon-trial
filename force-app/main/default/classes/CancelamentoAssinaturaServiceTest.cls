@isTest
public class CancelamentoAssinaturaServiceTest {

    @TestSetup
    static void makeData() {

        Account conta = TestUtils.criarConta(false);
        insert conta;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Contact contato = TestUtils.criarContato(conta, true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        insert contratoPai;

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId());
        insert contratoFilho;

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 150);
        insert pbe;

        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, produto, pbe, 1);
        quoteLine.IdVindiItemAssinatura__c = '799523';
        insert quoteLine;

        Product2 produtoAssinatura = TestUtils.criarProdutoCompletoDuplo();
        insert produtoAssinatura;

        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__Contract__c = contratoFilho.Id;
        assinatura.SBQQ__Product__c = produtoAssinatura.Id;
        assinatura.SBQQ__Quantity__c = 3;
        assinatura.SBQQ__OriginalQuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__QuoteLine__c = quoteLine.Id;
        assinatura.Status__c = 'Ativo';
        insert assinatura;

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
        empresa.Valor__c = '0.3';
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        insert empresa;
    }

    @isTest
    static void deveProcessarUmaAssinaturaComSucesso() {

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('GetProductItemSubscriptionResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mockAssinatura);
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetBillsResource');
		mock2.setStatusCode(200); 
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mock2);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);


        SBQQ__Subscription__c assinatura = [
            SELECT Id, SBQQ__Account__c,Name,SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c
            FROM SBQQ__Subscription__c
            LIMIT 1
        ];

        CancelamentoAssinaturaService.Request req = new CancelamentoAssinaturaService.Request();
        req.flags = new List<Boolean>{true};
        req.isentarMultaNaoCompensatoria = true;

        CalculadoraCancelamentoModel item = new CalculadoraCancelamentoModel();
        item.assinatura = assinatura;

        CalculadoraCancelamentoModel[] itens = new List<CalculadoraCancelamentoModel>{item};

        CalculadoraCancelamentoController.FlowInputs input = new CalculadoraCancelamentoController.FlowInputs();
        input.isentarMultaNaoCompensatoria = true;
        input.calculadoraCancelamentoListModel = itens;
        Test.startTest();
            CalculadoraCancelamentoController.FlowOutputs output = CalculadoraCancelamentoController.calcular(new List<CalculadoraCancelamentoController.FlowInputs>{
                input
            })[0];
            req.itens = output.calculadoraCancelamentoListModel;

            List<CancelamentoAssinaturaService.Request> entradas = new List<CancelamentoAssinaturaService.Request>{ req };

            CancelamentoAssinaturaService.Response resultado =
                CancelamentoAssinaturaService.filtrar(entradas)[0];
        Test.stopTest();
        System.assertNotEquals(null, resultado);
        System.assertEquals(assinatura.Name, resultado.nomeAssinaturasSelecionadas);
        System.assertEquals('Nenhum', resultado.nomeAssinaturasRevertidas);
    }
}
