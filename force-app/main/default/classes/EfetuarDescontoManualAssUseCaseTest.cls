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
<<<<<<< HEAD
        cartaDeCredito.Data_de_emissao__c = Date.today();
=======
>>>>>>> c4f35296fc77d9fdde82e0f42dc6abef0e2957d5
        insert cartaDeCredito;
    }

    @isTest
    public static void deveEfetuarDescontoComSucessoTest() {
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
<<<<<<< HEAD

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Carta_de_Credito__c carta = [SELECT Id, Valor_disponivel__c, Conta__c, Status__c FROM Carta_de_Credito__c LIMIT 1];
=======
        System.debug('valor total líquido da assinatura >>>> ' + assinatura.Valor_Total_Liquido_da_Assinatura__c);

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Carta_de_Credito__c carta = [SELECT Id, Valor_disponivel__c FROM Carta_de_Credito__c LIMIT 1];
>>>>>>> c4f35296fc77d9fdde82e0f42dc6abef0e2957d5

        EfetuarDescontoManualAssUseCase.Parametros parametros = new EfetuarDescontoManualAssUseCase.Parametros();
        parametros.IdAssinatura = assinatura.Id;
        parametros.IdCaso = caso.Id;
        parametros.IdCartaDeCredito = carta.Id;
        parametros.valorCartaCredito = carta.Valor_disponivel__c;
        parametros.valorProximaMensalidade = 1291.70;
        parametros.ciclosDescontados = 4;

        Test.startTest();
        new EfetuarDescontoManualAssUseCase(parametros).iniciar();
<<<<<<< HEAD
        Integer quantidadeDeCalloutEnviados = Limits.getCallouts();
=======
>>>>>>> c4f35296fc77d9fdde82e0f42dc6abef0e2957d5
        Test.stopTest();

        assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        caso = TestUtils.obterPrimeiroCasoEncontrado();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        Resgate_de_Credito__c resgateDeCredito = TestUtils.obterPrimeiroResgateDeCreditoEncontrado();
        List<Log__c> logs = [SELECT Id, Tipo__c, Excecao__c, Dados_Requisicao__c, Dados_Resposta__c FROM Log__c];

<<<<<<< HEAD
        System.assertEquals(8.93, assinatura.SBQQ__Discount__c);
        System.assertEquals(CasePickListsValues.FINALIZADO, caso.Status);

        System.assertEquals(ResgateTipoDeRegistro.DESCONTO_MENSALIDADE, resgate.RecordTypeId);
        System.assertEquals(ResgatePickListsValues.CONCLUIDO, resgate.Status__c);
        System.assertEquals(4, resgate.Quantidade_de_ciclos_descontados__c);

        System.assertEquals(125.00, resgateDeCredito.Valor_resgatado__c);
        System.assertEquals(resgate.Id, resgateDeCredito.Resgate__c);

        System.assertEquals(3, quantidadeDeCalloutEnviados);
    }
}
=======
        System.debug('desconto da ass >>>> ' + assinatura.SBQQ__Discount__c);
        System.debug('status do caso >>>> ' + caso.Status);
        System.debug('resgate >>>> ' + resgate);
        System.debug('resgateDeCredito >>>> ' + resgateDeCredito);
        System.debug('logs >>>> ' + logs);
    }
}
>>>>>>> c4f35296fc77d9fdde82e0f42dc6abef0e2957d5
