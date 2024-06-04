@isTest
public class AplicarDescontoAssinaturaVindiUCaseTest {

    @TestSetup
    static void makeData() {
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Assinatura_Flow__c = true;
        insert tf;
        
        Account conta = TestUtils.criarConta(true);
        
        TestUtils.criarContato(conta, true);
        
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
        
        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, false);
        quote.SBQQ__Type__c = 'Renewal';
        insert quote;
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        linha.IdVindiItemAssinatura__c = '799523';
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id, quote.Id);
        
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

        request = new Request_Parameters__c();
        request.Name = 'DeletaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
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
        request.Name = 'CriarFaturaNoPeriodoVindi';
        request.Endpoint__c = '/periods/{id}/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveAbaterFaturaAbertaParcialmenteComCreditoComSucessoTest() {
        mockCalloutServices();
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Log log = new Log();

        EfetuarReducaoAssinaturaUseCase.ParametroProcesso parametroProcesso = new EfetuarReducaoAssinaturaUseCase.ParametroProcesso();
        parametroProcesso.credito = 100;
        parametroProcesso.diariasContratadas = 2;
        parametroProcesso.diariasAlteradas = 1;
        parametroProcesso.totalCiclos = 3;
        parametroProcesso.cicloAtual = 1;

        Test.startTest();
        AplicarDescontoAssinaturaVindiUseCase useCase = new AplicarDescontoAssinaturaVindiUseCase(assinatura, log, parametroProcesso);
        useCase.executar();
        Test.stopTest();

        Assert.areEqual(0, useCase.obterValorCredito(), 'Não deve sobrar crédito disponível');
    }

    @isTest
    public static void deveAbaterFaturaAbertaTotalmenteComCreditoComSucessoTest() {
        mockCalloutServices();
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Log log = new Log();

        EfetuarReducaoAssinaturaUseCase.ParametroProcesso parametroProcesso = new EfetuarReducaoAssinaturaUseCase.ParametroProcesso();
        parametroProcesso.credito = 296.45;
        parametroProcesso.diariasContratadas = 2;
        parametroProcesso.diariasAlteradas = 1;
        parametroProcesso.totalCiclos = 3;
        parametroProcesso.cicloAtual = 1;

        Test.startTest();
        AplicarDescontoAssinaturaVindiUseCase useCase = new AplicarDescontoAssinaturaVindiUseCase(assinatura, log, parametroProcesso);
        useCase.executar();
        Test.stopTest();

        Assert.areEqual(0, useCase.obterValorCredito(), 'Não deve sobrar crédito disponível');
    }

    @isTest
    public static void deveAbaterFaturaAbertaTotalmenteEDeveSobrarCreditoAposAbatimentoComSucessoTest() {
        mockCalloutServices();
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Log log = new Log();

        EfetuarReducaoAssinaturaUseCase.ParametroProcesso parametroProcesso = new EfetuarReducaoAssinaturaUseCase.ParametroProcesso();
        Decimal creditoInicial = 2000;
        parametroProcesso.credito = creditoInicial;
        parametroProcesso.diariasContratadas = 2;
        parametroProcesso.diariasAlteradas = 1;
        parametroProcesso.totalCiclos = 3;
        parametroProcesso.cicloAtual = 1;
        

        Test.startTest();
        AplicarDescontoAssinaturaVindiUseCase useCase = new AplicarDescontoAssinaturaVindiUseCase(assinatura, log, parametroProcesso);
        useCase.executar();
        Test.stopTest();

        Assert.isTrue(useCase.obterValorCredito() > 0, 'Deve sobrar crédito disponível após abatimento');
        Assert.isTrue(creditoInicial > useCase.obterValorCredito(), 'Deve ter consumido crédito para abatimento');
    }

    @isTest
    public static void deveOcorrerFalhaNaAplicacaoDoDescontoTest() {
        mockCalloutServices();

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Vindi__c = '';
        update conta;

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Log log = new Log();

        EfetuarReducaoAssinaturaUseCase.ParametroProcesso parametroProcesso = new EfetuarReducaoAssinaturaUseCase.ParametroProcesso();
        Decimal creditoInicial = 100;
        parametroProcesso.credito = creditoInicial;
        parametroProcesso.diariasContratadas = 2;
        parametroProcesso.diariasAlteradas = 1;
        parametroProcesso.totalCiclos = 3;
        parametroProcesso.cicloAtual = 1;

        Test.startTest();
        AplicarDescontoAssinaturaVindiUseCase useCase = new AplicarDescontoAssinaturaVindiUseCase(assinatura, log, parametroProcesso);
        useCase.executar();
        Test.stopTest();

        Assert.areEqual(creditoInicial, useCase.obterValorCredito(), 'Não pode ter consumido crédito');
        Assert.isTrue(log.logs.size() == 1, 'Deve conter apenas 1 registro de Log armazenado');
    }

    private static void mockCalloutServices() {
        MultiHttpCalloutMock multiMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockGetBills = new StaticResourceCalloutMock();
        mockGetBills.setStaticResource('GetBillsResource');
        mockGetBills.setStatusCode(200);
        multiMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id=1260087+AND+status!=paid+AND+status!=canceled&per_page=50', mockGetBills);

        StaticResourceCalloutMock mockDeleteBill = new StaticResourceCalloutMock();
        mockDeleteBill.setStaticResource('DeleteBillResource');
        mockDeleteBill.setStatusCode(200);
        multiMock.addRequestMock('callout:Vindi/bills/6061715', mockDeleteBill);

        StaticResourceCalloutMock mockDiscount = new StaticResourceCalloutMock();
        mockDiscount.setStaticResource('PostDiscountResource');
        mockDiscount.setStatusCode(201);
        multiMock.addRequestMock('callout:Vindi/discounts', mockDiscount);

        StaticResourceCalloutMock mockRemitirFatura = new StaticResourceCalloutMock();
        mockRemitirFatura.setStaticResource('FaturaEmitidaNoPeriodoVindi');
        mockRemitirFatura.setStatusCode(201);
        multiMock.addRequestMock('callout:Vindi/periods/9916507/bills', mockRemitirFatura);

        Test.setMock(HttpCalloutMock.class, multiMock);
    }
}