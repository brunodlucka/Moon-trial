/**
 * @Author: Bruno Pereira
 * @Descrição: Classe de Teste
 * @Data: 05/10/2021
 */
@isTest
global class AssinaturaVindiCalloutTest {

    @testSetup 
    static void criarDadosTeste(){

		Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'CriarAssinaturaVindi';
        request.Endpoint__c = '/subscriptions';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

		Request_Parameters__c request2 = new Request_Parameters__c ();
        request2.Name = 'AtualizaClienteVindi';
        request2.Endpoint__c = '/customers';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'PUT';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';

        Request_Parameters__c request3 = new Request_Parameters__c ();
        request3.Name = 'AtualizaAssinaturaVindi';
        request3.Endpoint__c = '/subscriptions/';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'PUT';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';
        
        Request_Parameters__c request4 = new Request_Parameters__c ();
        request4.Name = 'DeletaAssinaturaVindi';
        request4.Endpoint__c = '/subscriptions/';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'DELETE';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';

        Request_Parameters__c request5 = new Request_Parameters__c();
        request5.name = 'ConsultaAssinaturaVindi';
        request5.Endpoint__c = '/subscriptions/';
        request5.Content_Type__c = 'Application/json';
        request5.Method__c = 'GET';
        request5.TimeOut__c = 20000;
        request5.Named_Credential__c = 'Vindi';

        Request_Parameters__c request6 = AssinaturaVindiCalloutFixtures.criarParametroGerarPeriodoNaAssinaturaVindi();

        Request_Parameters__c request7 = new Request_Parameters__c();
        request7.name = 'ConsultaProductItemAssinaturaVindi';
        request7.Endpoint__c = '/subscriptions/{id}/product_items';
        request7.Content_Type__c = 'Application/json';
        request7.Method__c = 'GET';
        request7.TimeOut__c = 20000;
        request7.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c> {request, request2, request3, request4, request5, request6, request7};

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;
        
        Empresa__c configuracao = new Empresa__c();
        configuracao.Name = 'PlanId';
        configuracao.Valor__c = '63984';
        insert configuracao;

       Account conta = TestUtils.criarConta(false);
        conta.Type = 'Prospect';
        insert conta;
        
       Contact contato = TestUtils.criarContato(conta, true);
        
       Opportunity opp = TestUtils.criarOportunidade(conta, contato, OpportunityPickListsValues.CARTAO_CREDITO, true);
       SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);
       Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.IdVindi__c = '1234';
       Product2 adesao = TestUtils.criarProdutoTaxaDeAdesao();
        adesao.IdVindi__c = '1235';

       List<Product2> listaProdutos = new List<Product2>();
       listaProdutos.add(basico);
       listaProdutos.add(adesao);
       insert listaProdutos;

       List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
       Id catalogoPadraoId = Test.getStandardPricebookId();
       PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
       entradasPadrao.add(bookBasico);

       PricebookEntry bookAdesao = TestUtils.criarPricebookEntry(catalogoPadraoId, adesao, 50.0);
       entradasPadrao.add(bookAdesao);
       insert entradasPadrao;

       List<SBQQ__QuoteLine__c> linhasCotacao = new List<SBQQ__QuoteLine__c>();
       linhasCotacao.add(TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7));
       linhasCotacao.add(TestUtils.criarLinhaDeCotacao(quote, adesao, bookAdesao, 1));
       insert linhasCotacao;

    }
     
    @isTest 
    static void faseDiferenteFechadoGanhoTeste(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        op.SBQQ__PrimaryQuote__c = TestUtils.obterPrimeiraCotacaoEncontrada().Id;
        update op;

        Test.startTest();
        op.Bypass_Validacao__c = true;
        op.StageName = 'Aguardando Aceite';
        update op;
        Test.stopTest();

        List<Account> la = [SELECT Id FROM Account WHERE Type = 'Cliente'];
        System.AssertEquals(0,la.size());
    }

	@isTest 
    static void triggerFlowComCheckBoxDesmarcadaTeste(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        op.SBQQ__PrimaryQuote__c = TestUtils.obterPrimeiraCotacaoEncontrada().Id;
        update op;

        TriggerFlow__c  tf = [SELECT ID, Oportunidade_Trigger__c FROM TriggerFlow__c LIMIT 1];
        tf.Oportunidade_Trigger__c = false;
        update tf;

        Test.startTest();
        op.Bypass_Validacao__c = true;
        op.StageName = 'Fechado Ganho';
        update op;
        Test.stopTest();

        List<Account> la = [SELECT Id FROM Account WHERE Type = 'Cliente'];
        System.AssertEquals(0,la.size());
    }
    
    @isTest 
    static void parametrosErradosTeste(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaFailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        op.SBQQ__PrimaryQuote__c = TestUtils.obterPrimeiraCotacaoEncontrada().Id;

        Test.startTest();
        Test.enableChangeDataCapture();
        op.Bypass_Validacao__c = true;
        op.StageName = 'Fechado Ganho';
        update op;
        Test.getEventBus().deliver();
        Test.stopTest();
        
        List<Account> la = [SELECT Id FROM Account WHERE Type = 'Prospect'];
        System.AssertEquals(1,la.size());
    }

    @isTest
    static void atualizarDataVencimentoTest(){
        string ID_ASSINATURA_VINDI = '205145';
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        AssinaturaVindiCallout.SubscriptionUpdateDueDay subDueDay = new AssinaturaVindiCallout.SubscriptionUpdateDueDay();        
        subDueDay.payment_method_code = VindiUtils.BANCO_DO_BRASIL_CODE;
        subDueDay.billing_trigger_type = 'day_of_month';
        subDueDay.billing_trigger_day = '12';

        Test.startTest();
        AssinaturaVindiCallout testCallout = new AssinaturaVindiCallout();
        AssinaturaVindiCallout.SubscriptionResponse response = testCallout.atualizarDataVencimento(subDueDay, ID_ASSINATURA_VINDI);
		Test.stopTest();
        
        System.assert(response.subscription != null);
    }
    
    @isTest
    static void atualizarAssinaturaTest(){
        string ID_ASSINATURA_VINDI = '205145';
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        AssinaturaVindiCallout.PaymentProfile paymentProfile = new AssinaturaVindiCallout.PaymentProfile();        
        paymentProfile.id = '929458';

        Test.startTest();
        AssinaturaVindiCallout testCallout = new AssinaturaVindiCallout();
        AssinaturaVindiCallout.SubscriptionResponse response = testCallout.atualizar(paymentProfile, ID_ASSINATURA_VINDI);
		Test.stopTest();
        
        System.assert(response.subscription != null);
    }

      
    @isTest
    static void atualizarAssinaturaBancoTest(){
        string ID_ASSINATURA_VINDI = '205145';
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        AssinaturaVindiCallout.PaymentProfile paymentProfile = new AssinaturaVindiCallout.PaymentProfile();        
        paymentProfile.id = '929458';

        Test.startTest();
        AssinaturaVindiCallout testCallout = new AssinaturaVindiCallout();
        AssinaturaVindiCallout.SubscriptionResponse response = testCallout.atualizar(paymentProfile, ID_ASSINATURA_VINDI, VindiUtils.ITAU);
		Test.stopTest();
        
        System.assert(response.subscription != null);
    }

    @isTest
    static void obterAssinaturaTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Log log = new Log();

        Test.startTest();
        AssinaturaVindiCallout.SubscriptionResponse response = new AssinaturaVindiCallout(log).obterAssinatura('566857');
        log.salvar();
		Test.stopTest();

        AssinaturaVindiCallout.ProductItem productItem1 = response.subscription.obterProduto(response.subscription.product_items.get(1).product.id);
        Decimal valorDesconto1 = productItem1.calcularDescontoMensalAssinatura();
        Decimal valorTotalDesconto1 = productItem1.calcularDescontoTotalAssinatura();
        
        AssinaturaVindiCallout.ProductItem productItem2 = response.subscription.obterProduto(response.subscription.product_items.get(2).product.id);
        Decimal valorDesconto2 = productItem2.calcularDescontoMensalAssinatura();
        Decimal valorTotalDesconto2 = productItem2.calcularDescontoTotalAssinatura();
    
        System.assertEquals(60, valorDesconto1);
        System.assertEquals(540, valorTotalDesconto1);
        System.assertEquals(430.56, valorDesconto2);
        System.assertEquals(3875.04, valorTotalDesconto2);
    }
    
    @isTest
    static void cadastrarAssinaturaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Quote__c quote = [SELECT  Id, 
                                        SBQQ__Account__c,
                                        SBQQ__Opportunity2__c,
                                        Dados_Pagamento_Enviado_a_Vindi__c,
                                        SBQQ__NetAmount__c,
                                        SBQQ__Status__c,
                                        SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c,
                                        Forma_de_Pagamento__c,
                                        SBQQ__Opportunity2__r.IdVindiPerfilPagamento__c,
                                        SBQQ__Opportunity2__r.Forma_de_Pagamento__c,
                                        SBQQ__Opportunity2__r.Banco__c,
                                        SBQQ__Opportunity2__r.Data_de_Vencimento__c,
                                        Parcelamento__c,
                                        Recorrencia__c
                                FROM SBQQ__Quote__c LIMIT 1];

        quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c = OpportunityPickListsValues.DEBITO_CONTA;
        quote.SBQQ__Opportunity2__r.Banco__c = 'itau';
        quote.SBQQ__Opportunity2__r.Data_de_Vencimento__c = String.valueOf(Date.today().addDays(10));
        update quote;

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        AssinaturaVindiCallout callout = new AssinaturaVindiCallout();

        Test.startTest();
        conta.Id_Assinatura_Vindi__c = null;
        AssinaturaVindiCallout.SubscriptionResponse response = callout.cadastrar(quote, conta);
        callout.salvarLogs(quote);
		Test.stopTest();

        System.assert(response.criouAssinaturaComSucesso());
    }

    @isTest
    static void deletarAssinaturaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockDeletaAssinaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        Test.setMock(HttpCalloutMock.class, mockDeletaAssinaturaVindi);

        Test.startTest();
        AssinaturaVindiCallout.SubscriptionResponse response = new AssinaturaVindiCallout().deletarAssinatura(conta.Id_Assinatura_Vindi__c);
		Test.stopTest();

        System.assert(response.subscription != null);
    }

    @isTest
    static void gerarPeriodoNaAssinaturaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        HttpCalloutMock mock = AssinaturaVindiCalloutFixtures.criarMockCriarPeriodoNaAssinaturaVindi();
        
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        AssinaturaVindiCallout.SubscriptionResponse response = new AssinaturaVindiCallout().gerarPeriodoNaAssinatura(conta.Id_Assinatura_Vindi__c);
        Test.stopTest();

        System.assertNotEquals(null, response, 'Deveria gerar período com sucesso');
    }

    @isTest
    static void obterAssinaturaPorCustomerTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Log log = new Log();

        Test.startTest();
        AssinaturaVindiCallout.SubscriptionResponse response = new AssinaturaVindiCallout(log).obterAssinaturaPorCustomer('1260087');
        log.salvar();
		Test.stopTest();

        Assert.isNotNull(response, 'O response não pode ser nulo.');
    }

    @isTest
    static void obterProductItemsTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProductItemSubscriptionResource');
        mock.setHeader('Total', '100');
        mock.setHeader('Per-Page', '50');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mock);

        StaticResourceCalloutMock mockPaginado = new StaticResourceCalloutMock();
        mockPaginado.setStaticResource('GetProductItemSubscriptionResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50&page=2', mockPaginado);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Log log = new Log();

        Test.startTest();
        AssinaturaVindiCallout.ProductItemResponse response = new AssinaturaVindiCallout(log).obterProductItems('566857');
        log.salvar();
		Test.stopTest();

        Assert.isNotNull(response, 'O response não pode ser nulo.');
        Assert.isFalse(response.product_items.isEmpty(), 'O array de product_items deve conter registros.');
    }
}