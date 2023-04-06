/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe de Teste da CalculoValoresAssinaturaController
 * @Data: 23/12/2021
 */

@isTest
public class CalculoValoresAssinaturaControllerTest {

    @testSetup
    public static void criarDadosTesteConsulta() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'ConsultaFaturaVindi';
        request2.Endpoint__c = '/bills';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'GET';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        insert request2;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        basico.IdVindi__c = '172758';
        insert basico;

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        assBasico.Valor_do_desconto_por_diaria__c = 70;
        insert assBasico;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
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
    public static void chamarCalculoDowngradeTest() {    
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Product2 produto = [SELECT Id, Name, IdVindi__c FROM Product2 LIMIT 1];
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock);
               
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetBillsResource');        
        String data = assinatura.CreatedDate.format().substringBefore(' ');
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=status=paid+AND+created_at%3E='+data+'+AND+subscription_id='+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock2);
  		
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        List<CalculoValoresAssinaturaController.FlowInputs> listFlowInputs = new List<CalculoValoresAssinaturaController.FlowInputs>();
        CalculoValoresAssinaturaController.FlowInputs flowInputs = new CalculoValoresAssinaturaController.FlowInputs();
        flowInputs.assinaturaId = assinatura.Id;
        flowInputs.diasAlterados = 4;
        flowInputs.tipoOperacao = 'DOWNGRADE';
        flowInputs.isentarMultaNaoCompensatoria = true;
        flowInputs.isentarMultaPermanenciaMinima = true;
        flowInputs.valorProdutoDowngrade = 500;
        listFlowInputs.add(flowInputs);

        Test.startTest();
        List<CalculoValoresAssinaturaController.FlowOutputs> flowOutputs = CalculoValoresAssinaturaController.calcular(listFlowInputs);
        Test.stopTest();

        System.assertEquals(4, flowOutputs[0].cicloAtual);
        System.assertEquals(12, flowOutputs[0].totalCiclos);
        System.assertEquals(0, flowOutputs[0].multaNaoCompensatoria.setScale(2));
        System.assertEquals(0, flowOutputs[0].multaPermanenciaMinima.setScale(2));
        System.assertEquals(1016.40, flowOutputs[0].credito.setScale(2));
        System.assertEquals(75.22, flowOutputs[0].novaMensalidadePlanoAtual.setScale(2));
        System.assertEquals(250, flowOutputs[0].mensalidadePlanoDowngrade.setScale(2));
        System.assertEquals(1585.40, flowOutputs[0].novoValorTotal.setScale(2));
    }

    @isTest
    public static void chamarCalculoUpgradeTest() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Product2 produto = [SELECT Id, Name, IdVindi__c FROM Product2 LIMIT 1];
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock);
               
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetBillsResource');        
        String data = assinatura.CreatedDate.format().substringBefore(' ');
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=status=paid+AND+created_at%3E='+data+'+AND+subscription_id='+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock2);
  		
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        List<CalculoValoresAssinaturaController.FlowInputs> listFlowInputs = new List<CalculoValoresAssinaturaController.FlowInputs>();
        CalculoValoresAssinaturaController.FlowInputs flowInputs = new CalculoValoresAssinaturaController.FlowInputs();
        flowInputs.assinaturaId = assinatura.Id;
        flowInputs.diasAlterados = 4;
        flowInputs.tipoOperacao = 'UPGRADE';
        flowInputs.isentarMultaNaoCompensatoria = true;
        flowInputs.isentarMultaPermanenciaMinima = true;
        flowInputs.valorProdutoUpgrade = 800;
        listFlowInputs.add(flowInputs);

        Test.startTest();
        List<CalculoValoresAssinaturaController.FlowOutputs> flowOutputs = CalculoValoresAssinaturaController.calcular(listFlowInputs);
        Test.stopTest();

        System.assertEquals(4, flowOutputs[0].cicloAtual);
        System.assertEquals(12, flowOutputs[0].totalCiclos);
        System.assertEquals(0, flowOutputs[0].multaNaoCompensatoria.setScale(2));
        System.assertEquals(0, flowOutputs[0].multaPermanenciaMinima.setScale(2));
        System.assertEquals(1016.40, flowOutputs[0].credito.setScale(2));
        System.assertEquals(75.22, flowOutputs[0].novaMensalidadePlanoAtual.setScale(2));
        System.assertEquals(400, flowOutputs[0].mensalidadePlanoUpgrade.setScale(2));
        System.assertEquals(2785.40, flowOutputs[0].novoValorTotal.setScale(2));
    }

    @isTest
    public static void chamarCalculoReducaoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
        mock1.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857', mock1);
        
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetBillsReducaoDiariasResource');
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        String data = assinatura.CreatedDate.format().substringBefore(' ');
        multiStaticMock.addRequestMock('callout:Vindi/bills?query=status=paid+AND+created_at%3E='+data+'+AND+subscription_id='+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock2);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        /*SBQQ__QuoteLine__c linha = TestUtils.obterPrimeiraQuoteLineEncontrada();
        linha.IdVindiItemAssinatura__c = '813381';
        update linha;*/

        Account conta = TestUtils.obterPrimeiraContaEncontrada();        
        Product2 produto = [SELECT Id, Name, IdVindi__c FROM Product2 LIMIT 1];

        List<CalculoValoresAssinaturaController.FlowInputs> listFlowInputs = new List<CalculoValoresAssinaturaController.FlowInputs>();
        CalculoValoresAssinaturaController.FlowInputs flowInputs = new CalculoValoresAssinaturaController.FlowInputs();
        flowInputs.assinaturaId = assinatura.Id;
        flowInputs.diasAlterados = 4;
        flowInputs.tipoOperacao = 'REDUCAO';
        flowInputs.isentarMultaNaoCompensatoria = true;
        flowInputs.isentarMultaPermanenciaMinima = true;
        listFlowInputs.add(flowInputs);

        Test.startTest();
        List<CalculoValoresAssinaturaController.FlowOutputs> flowOutputs = CalculoValoresAssinaturaController.calcular(listFlowInputs);
        Test.stopTest();

        System.assertEquals(4, flowOutputs[0].cicloAtual);
        System.assertEquals(12, flowOutputs[0].totalCiclos);
        System.assertEquals(0, flowOutputs[0].multaNaoCompensatoria.setScale(2));
        System.assertEquals(0, flowOutputs[0].multaPermanenciaMinima.setScale(2));
        System.assertEquals(28.57, flowOutputs[0].credito.setScale(2));
        System.assertEquals(71.65, flowOutputs[0].novaMensalidade.setScale(2));
        System.assertEquals(null, flowOutputs[0].mensalidadePlanoUpgrade);
    }

    @isTest
    public static void chamarCalculoCancelamentoTest() {
        SBQQ__Subscription__c assBasico = [SELECT Id, Name, SBQQ__Account__c, SBQQ__Account__r.Id_Assinatura_Vindi__c, SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, CreatedDate, SBQQ__QuoteLine__r.SBQQ__TotalDiscountAmount__c, DiariasNaoUtilizadas__c, DiariasUtilizadas__c, SBQQ__Contract__c, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__Product__r.Name, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, Status__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c 
                                            WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];
        
        Contrato_Pai__c contratoPai = [SELECT ID, Data_Inicio__c FROM Contrato_Pai__c limit 1];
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

    @isTest
    public static void cenarioExcecaoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Product2 produto = [SELECT Id, Name, IdVindi__c FROM Product2 LIMIT 1];

        List<CalculoValoresAssinaturaController.FlowInputs> listFlowInputs = new List<CalculoValoresAssinaturaController.FlowInputs>();
        CalculoValoresAssinaturaController.FlowInputs flowInputs = new CalculoValoresAssinaturaController.FlowInputs();
        flowInputs.assinaturaId = assinatura.Name;
        flowInputs.tipoOperacao = 'ABC';
        flowInputs.isentarMultaNaoCompensatoria = true;
        flowInputs.isentarMultaPermanenciaMinima = true;
        listFlowInputs.add(flowInputs);

        Test.startTest();
        List<CalculoValoresAssinaturaController.FlowOutputs> flowOutputs = CalculoValoresAssinaturaController.calcular(listFlowInputs);
        Test.stopTest();

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(log != null);
    }

}