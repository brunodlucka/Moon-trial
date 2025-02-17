@isTest
public class EfetuarDescontoManualAssUseCaseTest {
    
    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        request = new Request_Parameters__c();
        request.name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        request = new Request_Parameters__c();
        request.Name = 'CriarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        insert request;

        Request_Parameters__c request5 = new Request_Parameters__c();
        request5.name = 'ConsultarParcelinhasSAP';
        request5.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request5.Content_Type__c = 'Application/json';
        request5.Method__c = 'GET';
        request5.TimeOut__c = 20000;
        request5.Named_Credential__c = 'SAP';
        insert request5;

        Request_Parameters__c parametroLoginSAP = ReconciliacaoSAPCallOutFixtures.criarParametroLoginSAP();
        insert parametroLoginSAP;

        Request_Parameters__c parametroReconciliacaoSAP = ReconciliacaoSAPCallOutFixtures.criarParametroReconciliacaoSAP();
        insert parametroReconciliacaoSAP;

        Id idDaTabelaDePreco = Test.getStandardPricebookId();

        Account conta = CriarCartaDeCreditoSAPUseCaseFixtures.criarConta();
        conta.Email__c = 'test@test.com';
        insert conta;

        SBQQ__Quote__c cotacao = CriarCartaDeCreditoSAPUseCaseFixtures.criarCotacao();
        insert cotacao;

        Product2 produto = CriarCartaDeCreditoSAPUseCaseFixtures.criarProduto();
        insert produto;

        PricebookEntry entradaDaTabelaDePreco = CriarCartaDeCreditoSAPUseCaseFixtures.criarEntradaDaTabelaDePreco(produto.Id, idDaTabelaDePreco);
        insert entradaDaTabelaDePreco;

        SBQQ__QuoteLine__c linhaDeCotacao = CriarCartaDeCreditoSAPUseCaseFixtures.criarLinhaDeCotacao(cotacao.Id, produto.Id, entradaDaTabelaDePreco.Id);
        linhaDeCotacao.IdVindiItemAssinatura__c = '813381';
        insert linhaDeCotacao;

        SBQQ__Subscription__c assinatura = CriarCartaDeCreditoSAPUseCaseFixtures.criarAssinatura(linhaDeCotacao.Id);
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__Quantity__c = 7;
        assinatura.SBQQ__ListPrice__c = 200;
        assinatura.SBQQ__NetPrice__c = 200;
        assinatura.SBQQ__Discount__c = 0;
        insert assinatura;

        Case caso = CriarCartaDeCreditoSAPUseCaseFixtures.criarCaso(conta.Id, assinatura.Id);
        insert caso;

        Carta_de_Credito__c cartaDeCredito = CriarCartaDeCreditoSAPUseCaseFixtures.criarCartaDeCredito('Redução de diárias', caso.Id, conta.Id, assinatura.Id);
        cartaDeCredito.Data_de_emissao__c = Date.today();
        insert cartaDeCredito;
    }

    @isTest
    public static void deveEfetuarDescontoComSucessoTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockDescontoVindi = new StaticResourceCalloutMock();
        mockDescontoVindi.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mockDescontoVindi);

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('callout:SAP/Login', mockLoginSap);

        StaticResourceCalloutMock mockReconciliacaoSap = new StaticResourceCalloutMock();
        mockReconciliacaoSap.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacaoSap);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=4637', mockParcelinhas);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);

        String data = assinatura.CreatedDate.format('dd/MM/yyyy');
        StaticResourceCalloutMock mockBills = new StaticResourceCalloutMock();
        mockBills.setStaticResource('GetBillsResource');
        mockBills.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857+AND+created_at%3E='+data+'&per_page=50', mockBills);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Carta_de_Credito__c carta = [SELECT Id, Valor_disponivel__c, Conta__c, Status__c FROM Carta_de_Credito__c LIMIT 1];

        EfetuarDescontoManualAssUseCase.Parametros parametros = new EfetuarDescontoManualAssUseCase.Parametros();
        parametros.IdAssinatura = assinatura.Id;
        parametros.IdCaso = caso.Id;
        parametros.IdCartaDeCredito = carta.Id;
        parametros.valorCartaCredito = carta.Valor_disponivel__c;
        parametros.valorProximaMensalidade = 1291.70;
        parametros.ciclosDescontados = 4;

        Test.startTest();
        EfetuarDescontoManualAssUseCase useCase = new EfetuarDescontoManualAssUseCase(parametros);
        useCase.iniciar();
        Integer quantidadeDeCalloutEnviados = Limits.getCallouts();
        Test.stopTest();

        assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        caso = TestUtils.obterPrimeiroCasoEncontrado();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        Resgate_de_Credito__c resgateDeCredito = TestUtils.obterPrimeiroResgateDeCreditoEncontrado();

        System.assertEquals(CasePickListsValues.FINALIZADO, caso.Status);
        System.assertEquals(ResgateTipoDeRegistro.CONSUMO_CREDITO, resgate.RecordTypeId);
        System.assertEquals(ResgatePickListsValues.CONCLUIDO, resgate.Status__c);
    }
}