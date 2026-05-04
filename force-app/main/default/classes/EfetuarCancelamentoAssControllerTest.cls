<<<<<<< HEAD
@isTest
public class EfetuarCancelamentoAssControllerTest {

    @testSetup 
    static void setup() {
        Account acc = TestUtils.criarConta(true);
        Contact c = TestUtils.criarContato(acc, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.DEBITO_CONTA, true);

        Contrato_Pai__c pai = TestUtils.criarContratoPai(acc, true);
        Contract filho = TestUtils.criarContratoFilho(false, acc, pai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        filho.SBQQ__Quote__c = quote.id;
        insert filho;
		
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        insert prod;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 200);
        insert pbe;
        
        Product2 prod3 = TestUtils.criarProdutoMulta();
        insert prod3;
        PricebookEntry pbe3 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod3, 200);
        insert pbe3;
        
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, prod, pbe, 4);
		quoteLine.IdVindiItemAssinatura__c = '844033';
        insert quoteLine;
        
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho, quoteLine);

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request = new Request_Parameters__c();
        request.name = 'ConsultaPedidosVendaSap';
        request.Endpoint__c = '/Orders';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'CriaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletarProdutosNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @isTest 
    public static void deveCancelarAssinaturaComSucessoTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Type = AccountPickListsValues.CLIENTE;
        update acc;

        List<CalculadoraCancelamentoModel> listModel = new List<CalculadoraCancelamentoModel>();
        CalculadoraCancelamentoModel model = new CalculadoraCancelamentoModel();
        model.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        model.debitosPendentes = 0;
        model.valorDiariasUtilizadas = 0;
        model.idsMultasEmAberto = new List<String>();
        model.multaNaoCompensatoria = 0;
        model.ciclosPagos = 0;
        model.totalCiclos = 0;
        model.valorPago = 0;
        model.saldoFinal = 0;
        listModel.add(model);
        
        EfetuarCancelamentoAssinaturaController.FlowInputs inputs = new EfetuarCancelamentoAssinaturaController.FlowInputs();
        inputs.calculadoraCancelamentoListModel = listModel;
        inputs.casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();
        inputs.motivoCancelamento = 'Contenção de gastos';
        inputs.flags = new List<Boolean>{true};
        inputs.listaFerramentasRetencao = '';
        inputs.qtdDiariasRevertidas = 2;
        inputs.valorLiquidoDiariasRevertidas = 2000;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapVazioResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+acc.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);
        
        StaticResourceCalloutMock mockCriaFaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('PostBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/' + acc.Id_Assinatura_Vindi__c + '?cancel_bills=true', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mock7 = new StaticResourceCalloutMock();
        mock7.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mock7);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        List<String> outputs = EfetuarCancelamentoAssinaturaController.iniciar(new List<EfetuarCancelamentoAssinaturaController.FlowInputs>{inputs});
        Test.stopTest();

        Assert.isNotNull(outputs);
        Assert.isTrue(outputs.size() == 1);
        Assert.isTrue(outputs[0] == 'Sucesso');
    }

    @isTest
    public static void deveCancelarAssinaturaComFalhaTest() {
        List<CalculadoraCancelamentoModel> listModel = new List<CalculadoraCancelamentoModel>();
        CalculadoraCancelamentoModel model = new CalculadoraCancelamentoModel();
        model.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        model.assinatura.SBQQ__Account__c = null; // invalidando assinatura removendo a conta

        model.debitosPendentes = 0;
        model.valorDiariasUtilizadas = 0;
        model.idsMultasEmAberto = new List<String>();
        model.multaNaoCompensatoria = 0;
        model.ciclosPagos = 0;
        model.totalCiclos = 0;
        model.valorPago = 0;
        model.saldoFinal = 0;
        listModel.add(model);
        
        EfetuarCancelamentoAssinaturaController.FlowInputs inputs = new EfetuarCancelamentoAssinaturaController.FlowInputs();
        inputs.calculadoraCancelamentoListModel = listModel;
        inputs.casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();
        inputs.motivoCancelamento = 'Contenção de gastos';

        Test.startTest();
        List<String> outputs = EfetuarCancelamentoAssinaturaController.iniciar(new List<EfetuarCancelamentoAssinaturaController.FlowInputs>{inputs});
        Test.stopTest();

        Assert.isNotNull(outputs);
        Assert.isTrue(outputs.size() == 1);
        Assert.isTrue(outputs[0] == 'Falha');
    }
=======
@isTest
public class EfetuarCancelamentoAssControllerTest {

    @testSetup 
    static void setup() {
        Account acc = TestUtils.criarConta(true);
        Contact c = TestUtils.criarContato(acc, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.DEBITO_CONTA, true);

        Contrato_Pai__c pai = TestUtils.criarContratoPai(acc, true);
        Contract filho = TestUtils.criarContratoFilho(false, acc, pai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        filho.SBQQ__Quote__c = quote.id;
        insert filho;
		
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        insert prod;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 200);
        insert pbe;
        
        Product2 prod3 = TestUtils.criarProdutoMulta();
        insert prod3;
        PricebookEntry pbe3 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod3, 200);
        insert pbe3;
        
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, prod, pbe, 4);
		quoteLine.IdVindiItemAssinatura__c = '844033';
        insert quoteLine;
        
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho, quoteLine);

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request = new Request_Parameters__c();
        request.name = 'ConsultaPedidosVendaSap';
        request.Endpoint__c = '/Orders';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'LoginSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.UserName_Login_SAP__c = 'SBOMONTREAL';
        request.Password_Login_SAP__c = 'Jarvis';
        request.Company_DB_Login_SAP__c = 'J@rv15@GM';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'CriaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'DeletarProdutosNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'DELETE';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @isTest 
    public static void deveCancelarAssinaturaComSucessoTest() {
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Type = AccountPickListsValues.CLIENTE;
        update acc;

        List<CalculadoraCancelamentoModel> listModel = new List<CalculadoraCancelamentoModel>();
        CalculadoraCancelamentoModel model = new CalculadoraCancelamentoModel();
        model.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        model.debitosPendentes = 0;
        model.valorDiariasUtilizadas = 0;
        model.idsMultasEmAberto = new List<String>();
        model.multaNaoCompensatoria = 0;
        model.ciclosPagos = 0;
        model.totalCiclos = 0;
        model.valorPago = 0;
        model.saldoFinal = 0;
        listModel.add(model);
        
        EfetuarCancelamentoAssinaturaController.FlowInputs inputs = new EfetuarCancelamentoAssinaturaController.FlowInputs();
        inputs.calculadoraCancelamentoListModel = listModel;
        inputs.casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();
        inputs.motivoCancelamento = 'Contenção de gastos';
        inputs.flags = new List<Boolean>{true};
        inputs.listaFerramentasRetencao = '';
        inputs.qtdDiariasRevertidas = 2;
        inputs.valorLiquidoDiariasRevertidas = 2000;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapVazioResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+acc.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);
        
        StaticResourceCalloutMock mockCriaFaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('PostBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mockDeletaAssinaturaVindi = new StaticResourceCalloutMock();
        mockCriaFaturaVindi.setStaticResource('DeleteAssinaturaVindiResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/' + acc.Id_Assinatura_Vindi__c + '?cancel_bills=true', mockCriaFaturaVindi);
        
        StaticResourceCalloutMock mock7 = new StaticResourceCalloutMock();
        mock7.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mock7);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        List<String> outputs = EfetuarCancelamentoAssinaturaController.iniciar(new List<EfetuarCancelamentoAssinaturaController.FlowInputs>{inputs});
        Test.stopTest();

        Assert.isNotNull(outputs);
        Assert.isTrue(outputs.size() == 1);
        Assert.isTrue(outputs[0] == 'Sucesso');
    }

    @isTest
    public static void deveCancelarAssinaturaComFalhaTest() {
        List<CalculadoraCancelamentoModel> listModel = new List<CalculadoraCancelamentoModel>();
        CalculadoraCancelamentoModel model = new CalculadoraCancelamentoModel();
        model.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        model.assinatura.SBQQ__Account__c = null; // invalidando assinatura removendo a conta

        model.debitosPendentes = 0;
        model.valorDiariasUtilizadas = 0;
        model.idsMultasEmAberto = new List<String>();
        model.multaNaoCompensatoria = 0;
        model.ciclosPagos = 0;
        model.totalCiclos = 0;
        model.valorPago = 0;
        model.saldoFinal = 0;
        listModel.add(model);
        
        EfetuarCancelamentoAssinaturaController.FlowInputs inputs = new EfetuarCancelamentoAssinaturaController.FlowInputs();
        inputs.calculadoraCancelamentoListModel = listModel;
        inputs.casoCancelamento = TestUtils.obterPrimeiroCasoEncontrado();
        inputs.motivoCancelamento = 'Contenção de gastos';

        Test.startTest();
        List<String> outputs = EfetuarCancelamentoAssinaturaController.iniciar(new List<EfetuarCancelamentoAssinaturaController.FlowInputs>{inputs});
        Test.stopTest();

        Assert.isNotNull(outputs);
        Assert.isTrue(outputs.size() == 1);
        Assert.isTrue(outputs[0] == 'Falha');
    }
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
}