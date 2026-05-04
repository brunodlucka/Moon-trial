@isTest
public with sharing class EfetuarDescontoManualAssControllerTest {
    @TestSetup
    static void criarDados(){
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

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
        assinatura.SBQQ__Quantity__c = 7;
        assinatura.SBQQ__ListPrice__c = 200;
        assinatura.SBQQ__NetPrice__c = 200;
        insert assinatura;

        Case caso = CriarCartaDeCreditoSAPUseCaseFixtures.criarCaso(conta.Id, assinatura.Id);
        insert caso;

        Carta_de_Credito__c cartaDeCredito = CriarCartaDeCreditoSAPUseCaseFixtures.criarCartaDeCredito('Redução de diárias', caso.Id, conta.Id, assinatura.Id);
        cartaDeCredito.Data_de_emissao__c = Date.today();
        insert cartaDeCredito;
    }

    @isTest
    public static void deveEfetuarDescontoManualComSucessoTest(){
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

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Carta_de_Credito__c cartaCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Decimal valorDaCarta = cartaCredito.Valor_disponivel__c;
        Decimal valorAssProximaMensalidade = 109.80;
        Integer ciclosDesc = 4;

        List<EfetuarDescontoManualAssController.FlowInput> inputs = new List<EfetuarDescontoManualAssController.FlowInput>();
        EfetuarDescontoManualAssController.FlowInput input = new EfetuarDescontoManualAssController.FlowInput();
        input.idAssinatura = assinatura.Id;
        input.idCaso = caso.Id;
        input.idCartaDeCredito = cartaCredito.Id;
        input.valorCartaCredito = valorDaCarta;
        input.valorProximaMensalidade = valorAssProximaMensalidade;
        input.ciclosDescontados = ciclosDesc;

        inputs.add(input);

        Test.startTest();
        List<EfetuarDescontoManualAssController.FlowOutput> outputs = EfetuarDescontoManualAssController.iniciar(inputs);
        Test.stopTest();

        List<Log__c> logs = [SELECT Id, Excecao__c, Tipo__c, Dados_Requisicao__c, Dados_Resposta__c FROM Log__c];

        System.assertEquals('sucesso', outputs.get(0).status, 'Deveria ter retornado sucesso!');
    }

    @isTest
    public static void deveEfetuarDescontoManualComFalhaTest(){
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

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Carta_de_Credito__c cartaCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Decimal valorDaCarta = cartaCredito.Valor_disponivel__c;
        Decimal valorAssProximaMensalidade = 109.80;
        Integer ciclosDesc = 4;

        List<EfetuarDescontoManualAssController.FlowInput> inputs = new List<EfetuarDescontoManualAssController.FlowInput>();
        EfetuarDescontoManualAssController.FlowInput input = new EfetuarDescontoManualAssController.FlowInput();
        input.valorCartaCredito = valorDaCarta;
        input.valorProximaMensalidade = valorAssProximaMensalidade;
        input.ciclosDescontados = ciclosDesc;

        inputs.add(input);

        Test.startTest();
        List<EfetuarDescontoManualAssController.FlowOutput> outputs = EfetuarDescontoManualAssController.iniciar(inputs);
        Test.stopTest();

        List<Log__c> logs = [SELECT Id, Excecao__c, Tipo__c, Dados_Requisicao__c, Dados_Resposta__c FROM Log__c];

        System.assertEquals('falha', outputs.get(0).status, 'Deveria ter retornado falha!');
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
