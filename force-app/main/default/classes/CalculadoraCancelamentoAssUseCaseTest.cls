@isTest
public class CalculadoraCancelamentoAssUseCaseTest {
    @TestSetup
    public static void criarDadosTest() {

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.ADESAO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        basico.IdVindi__c = '172758';

        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        completo.Valor_Maximo__c = 271.26;
        Product2 adesao = TestUtils.criarProdutoTaxaDeAdesao();
        List<Product2> listaProdutos = new List<Product2>{basico, completo, adesao};
        insert listaProdutos;

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, completo, 500.90);
        PricebookEntry bookAdesao = TestUtils.criarPricebookEntry(catalogoPadraoId, adesao, 600);
        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>{bookBasico, bookCompleto, bookAdesao};
        insert entradasPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 10);
        SBQQ__QuoteLine__c linhaAdesao = TestUtils.criarLinhaDeCotacao(quote, adesao, bookAdesao, 1);
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linhaBasico, linhaCompleto, linhaAdesao};
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Isento_Taxa_Adesao__c = true;
        contratoPai.Data_Inicio__c = DAte.today().addMonths(-12);
        insert contratoPai;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        assBasico.DiariasUtilizadas__c = 0;
        assBasico.Identificador_Multa__c = '846656@794,69';
        SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        assinaturas.add(assBasico);
        assinaturas.add(assCompleto);
        insert assinaturas;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'PercentualMultaNaoCompensatoria';
        empresa.Valor__c = '0.3';
        insert empresa;
    }

    @isTest
    public static void calcularCancelamentoParcial_Test() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);
        
        Contrato_Pai__c contratoPai = [SELECT ID, Data_Inicio__c FROM Contrato_Pai__c limit 1];

        SBQQ__Subscription__c assBasico = [SELECT Id, Valor_Total_Liquido_da_Assinatura__c, Name, SBQQ__Account__c, Valor_do_desconto_por_diaria__c, SBQQ__Account__r.Id_Assinatura_Vindi__c, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, CreatedDate, SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c, DiariasUtilizadas__c, DiariasNaoUtilizadas__c, SBQQ__Contract__c, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__Product__r.Name, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c 
                                            WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];

        Test.startTest();
        CalculadoraCancelamentoAssinaturaUseCase calculadoraCancelamentoUseCase = new CalculadoraCancelamentoAssinaturaUseCase(assBasico, 7, 12, 2, contratoPai.Data_Inicio__c);
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadoraCancelamentoUseCase.calcular();
        Test.stopTest();

        System.assertEquals(0, resultado.cicloAtual);
        System.assertEquals(12, resultado.totalCiclos);
        System.assertEquals(6, resultado.ciclosPagos);
        System.assertEquals(631.89, resultado.multaNaoCompensatoria.setScale(2));
        System.assertEquals(0, resultado.multaPermanenciaMinima);
        System.assertEquals(-74.49, resultado.saldoFinal.setScale(2));
        System.assertEquals(1778.70, resultado.valorPago);
        System.assertEquals(1221.30, resultado.debitosPendentes);
    }

    @isTest
    public static void calcularCancelamentoUltimaAssinatura_Test() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);
		Contrato_Pai__c contratoPai = [SELECT ID, Data_Inicio__c FROM Contrato_Pai__c limit 1];
        
        SBQQ__Subscription__c assBasico = [SELECT Id, Name, SBQQ__Account__c, UnitPrice_SAP__c,Valor_Total_Liquido_da_Assinatura__c, Valor_do_desconto_por_diaria__c, SBQQ__Account__r.Id_Assinatura_Vindi__c, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, CreatedDate, SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c, DiariasUtilizadas__c, DiariasNaoUtilizadas__c, SBQQ__Contract__c, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__Product__r.Name, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c 
                                            WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];

        Test.startTest();
        CalculadoraCancelamentoAssinaturaUseCase calculadoraCancelamentoUseCase = new CalculadoraCancelamentoAssinaturaUseCase(assBasico, 7, 12, 1, contratoPai.Data_Inicio__c.addMonths(6));
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadoraCancelamentoUseCase.calcular();
        Test.stopTest();

        System.assertEquals(0, resultado.cicloAtual);
        System.assertEquals(12, resultado.totalCiclos);
        System.assertEquals(6, resultado.ciclosPagos);
        System.assertEquals(631.89, resultado.multaNaoCompensatoria.setScale(2));
        System.assertEquals(0, resultado.multaPermanenciaMinima);
        System.assertEquals(250, resultado.multaAdesao);
        System.assertEquals(-324.49, resultado.saldoFinal.setScale(2));
        System.assertEquals(1778.70, resultado.valorPago);
        System.assertEquals(1221.30, resultado.debitosPendentes);
    }
	
    @isTest
    public static void calcularCancelamentoParaClienteQuePagouTaxaDeAdesao_Test() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetBillsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        SBQQ__Subscription__c assBasico = [SELECT Id, Name, Valor_Total_Liquido_da_Assinatura__c,  SBQQ__Account__c, Valor_do_desconto_por_diaria__c, SBQQ__Account__r.Id_Assinatura_Vindi__c, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, CreatedDate, SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c, DiariasUtilizadas__c, DiariasNaoUtilizadas__c, SBQQ__Contract__c, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__Product__r.Name, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c 
                                            WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];

        Contrato_Pai__c contratoPai = TestUtils.obterPrimeiroContratoPaiEncontrado();
        contratoPai.Isento_Taxa_Adesao__c = false;
        update contratoPai;

        Test.startTest();
        CalculadoraCancelamentoAssinaturaUseCase calculadoraCancelamentoUseCase = new CalculadoraCancelamentoAssinaturaUseCase(assBasico, 7, 12, 1, contratoPai.Data_Inicio__c);
        CalculadoraValoresAssinaturaUseCase.Resultado resultado = calculadoraCancelamentoUseCase.calcular();
        Test.stopTest();

        System.assertEquals(0, resultado.cicloAtual);
        System.assertEquals(12, resultado.totalCiclos);
        System.assertEquals(6, resultado.ciclosPagos);
        System.assertEquals(631.89, resultado.multaNaoCompensatoria.setScale(2));
        System.assertEquals(0, resultado.multaPermanenciaMinima);
        System.assertEquals(0, resultado.multaAdesao);
        System.assertEquals(-74.49, resultado.saldoFinal.setScale(2));
        System.assertEquals(1778.70, resultado.valorPago);
        System.assertEquals(1221.30, resultado.debitosPendentes);
    }

    @isTest
    public static void isentarMultas_Test() {
        SBQQ__Subscription__c assBasico = [SELECT Id, Name, SBQQ__Account__c, Valor_do_desconto_por_diaria__c, SBQQ__Account__r.Id_Assinatura_Vindi__c, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, CreatedDate, SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c, DiariasUtilizadas__c, DiariasNaoUtilizadas__c, SBQQ__Contract__c, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__Product__r.Name, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c 
                                            WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];
        assBasico.DiariasUtilizadas__c = 2;
        assBasico.DiariasNaoUtilizadas__c = 5;
        update assBasico;

        String data = assBasico.CreatedDate.format().substringBefore(' ');

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+assBasico.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetBillsResource');
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=status=paid+AND+created_at%3E='+data+'+AND+subscription_id='+assBasico.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock2);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        List<CalculoValoresAssinaturaController.FlowInputs> listFlowInputs = new List<CalculoValoresAssinaturaController.FlowInputs>();
        CalculoValoresAssinaturaController.FlowInputs flowInputs = new CalculoValoresAssinaturaController.FlowInputs();
        flowInputs.assinaturaId = assBasico.Id;
        flowInputs.diasAlterados = 5;
        flowInputs.tipoOperacao = 'CANCELAMENTO';
        flowInputs.isentarMultaNaoCompensatoria = true;
        flowInputs.isentarMultaPermanenciaMinima = true;
        flowInputs.isentarMultaAdesao = true;
        listFlowInputs.add(flowInputs);

		Contrato_Pai__c contratoPai = [SELECT ID, Data_Inicio__c FROM Contrato_Pai__c limit 1];

        Test.startTest();
        CalculadoraCancelamentoAssinaturaUseCase calculadoraCancelamentoUseCase = new CalculadoraCancelamentoAssinaturaUseCase(assBasico, 5, 12, 1, contratoPai.Data_Inicio__c);
        List<CalculoValoresAssinaturaController.FlowOutputs> flowOutputs = CalculoValoresAssinaturaController.calcular(listFlowInputs);
        Test.stopTest();

        System.assertEquals(12, flowOutputs[0].totalCiclos);
        System.assertEquals(6, flowOutputs[0].ciclosPagos);
        System.assertEquals(0, flowOutputs[0].multaNaoCompensatoria.setScale(2));
        System.assertEquals(0, flowOutputs[0].multaPermanenciaMinima.setScale(2));
        System.assertEquals(0, flowOutputs[0].multaAdesao.setScale(2));
        System.assertEquals(-44.40, flowOutputs[0].saldoFinal.setScale(2));
        System.assertEquals(1778.70, flowOutputs[0].valorPago.setScale(2));
        System.assertEquals(1221.30, flowOutputs[0].debitosPendentes.setScale(2));
    }
}