/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe de Teste da CalculoValoresAssinaturaController
 * @Data: 23/12/2021
 */

 @isTest
 public class CalculoValoresAssinaturaControllerTest {
 
     @testSetup
     public static void criarDadosTesteConsulta() {
<<<<<<< HEAD
=======

         List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
         Request_Parameters__c request = new Request_Parameters__c();
         request.name = 'ConsultaProductItemAssinaturaVindi';
         request.Endpoint__c = '/subscriptions/{id}/product_items';
         request.Content_Type__c = 'Application/json';
         request.Method__c = 'GET';
         request.TimeOut__c = 20000;
         request.Named_Credential__c = 'Vindi';
<<<<<<< HEAD
         insert request;
 
         Request_Parameters__c request2 = new Request_Parameters__c();
         request2.Name = 'ConsultaFaturaVindi';
         request2.Endpoint__c = '/bills';
         request2.Content_Type__c = 'Application/json';
         request2.Method__c = 'GET';
         request2.TimeOut__c = 20000;
         request2.Named_Credential__c = 'Vindi';
         insert request2;
=======
         requests.add(request);

         request = new Request_Parameters__c();
         request.Name = 'ConsultaFaturaVindi';
         request.Endpoint__c = '/bills';
         request.Content_Type__c = 'Application/json';
         request.Method__c = 'GET';
         request.TimeOut__c = 20000;
         request.Named_Credential__c = 'Vindi';
         requests.add(request);
 
         request = new Request_Parameters__c ();
         request.Name = 'ConsultarPeriodosVindi';
         request.Endpoint__c = '/periods';
         request.Content_Type__c = 'Application/json';
         request.Method__c = 'GET';
         request.TimeOut__c = 20000;
         request.Named_Credential__c = 'Vindi';
         requests.add(request);

         insert requests;         
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
 
         Account conta = TestUtils.criarConta(true);
         conta.Id_Vindi__c = '1270757';
         update conta;
 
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
         mock.setStaticResource('GetProductItemSubscriptionResource');
         multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mock);
                
         StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
         mock2.setStaticResource('GetBillsResource');        
         String data = assinatura.CreatedDate.format().substringBefore(' ');
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857+AND+created_at%3E='+data+'&per_page=50', mock2);
 
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id=1270757+AND+status!=paid+AND+status!=canceled&per_page=50', mock2);
<<<<<<< HEAD
=======

         StaticResourceCalloutMock mockConsultarTodasAsFaturasPorAssinatura = new StaticResourceCalloutMock();
         mockConsultarTodasAsFaturasPorAssinatura.setStaticResource('GetConsultarTodasAsFaturasPorAssinaturaResource');
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=subscription_id=566857+AND+status!=canceled&per_page=50', mockConsultarTodasAsFaturasPorAssinatura);

         StaticResourceCalloutMock mockObterPeriodosFuturos = new StaticResourceCalloutMock();
         mockObterPeriodosFuturos.setStaticResource('GetObterPeriodosFuturosResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A566857+AND+start_at%3E%3D2026-09-01', mockObterPeriodosFuturos);

         StaticResourceCalloutMock mockObterUsosPorPeriodoResource = new StaticResourceCalloutMock();
         mockObterUsosPorPeriodoResource.setStaticResource('GetObterUsosPorPeriodoResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods/20097797/usages', mockObterUsosPorPeriodoResource);

         StaticResourceCalloutMock mockObterUsosPorPeriodoFaturadoResource = new StaticResourceCalloutMock();
         mockObterUsosPorPeriodoFaturadoResource.setStaticResource('GetObterUsosPorPeriodoFaturadoResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods/19517653/usages', mockObterUsosPorPeriodoFaturadoResource);

         StaticResourceCalloutMock mockObterPeriodoNaoFaturado = new StaticResourceCalloutMock();
         mockObterPeriodoNaoFaturado.setStaticResource('GetConsultaPeriodosVindi');
         multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=566857&sort_by=cycle&sort_order=desc', mockObterPeriodoNaoFaturado);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
           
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
 
         System.assert(flowOutputs != null);
         System.assert(flowOutputs.size() > 0);
         System.assert(flowOutputs[0] != null);
     }
 
     @isTest
     public static void chamarCalculoUpgradeTest() {
         
         Account conta = TestUtils.obterPrimeiraContaEncontrada();
         SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
         Product2 produto = [SELECT Id, Name, IdVindi__c FROM Product2 LIMIT 1];
         
         MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
         
         StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
         mock.setStaticResource('GetProductItemSubscriptionResource');
         multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mock);
                
         StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
         mock2.setStaticResource('GetBillsResource');        
         String data = assinatura.CreatedDate.format().substringBefore(' ');
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857+AND+created_at%3E='+data+'&per_page=50', mock2);
    
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id=1270757+AND+status!=paid+AND+status!=canceled&per_page=50', mock2);
<<<<<<< HEAD
=======

         StaticResourceCalloutMock mockConsultarTodasAsFaturasPorAssinatura = new StaticResourceCalloutMock();
         mockConsultarTodasAsFaturasPorAssinatura.setStaticResource('GetConsultarTodasAsFaturasPorAssinaturaResource');
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=subscription_id=566857+AND+status!=canceled&per_page=50', mockConsultarTodasAsFaturasPorAssinatura);

         StaticResourceCalloutMock mockObterPeriodosFuturos = new StaticResourceCalloutMock();
         mockObterPeriodosFuturos.setStaticResource('GetObterPeriodosFuturosResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A566857+AND+start_at%3E%3D2026-09-01', mockObterPeriodosFuturos);

         StaticResourceCalloutMock mockObterUsosPorPeriodoResource = new StaticResourceCalloutMock();
         mockObterUsosPorPeriodoResource.setStaticResource('GetObterUsosPorPeriodoResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods/20097797/usages', mockObterUsosPorPeriodoResource);

         StaticResourceCalloutMock mockObterUsosPorPeriodoFaturadoResource = new StaticResourceCalloutMock();
         mockObterUsosPorPeriodoFaturadoResource.setStaticResource('GetObterUsosPorPeriodoFaturadoResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods/19517653/usages', mockObterUsosPorPeriodoFaturadoResource);

         StaticResourceCalloutMock mockObterPeriodoNaoFaturado = new StaticResourceCalloutMock();
         mockObterPeriodoNaoFaturado.setStaticResource('GetConsultaPeriodosVindi');
         multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=566857&sort_by=cycle&sort_order=desc', mockObterPeriodoNaoFaturado);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
 
     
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
         System.assert(flowOutputs != null);
         System.assert(flowOutputs.size() > 0);
         System.assert(flowOutputs[0] != null);
     }
 
     @isTest
     public static void chamarCalculoReducaoTest() {
         MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
         
         StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
         mock1.setStaticResource('GetProductItemSubscriptionResource');
         multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mock1);
         
         StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
         mock2.setStaticResource('GetBillsReducaoDiariasResource');
         
         SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
         String data = assinatura.CreatedDate.format().substringBefore(' ');
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857+AND+created_at%3E='+data+'&per_page=50', mock2);
 
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id=1270757+AND+status!=paid+AND+status!=canceled&per_page=50', mock2);
<<<<<<< HEAD
=======

         StaticResourceCalloutMock mockConsultarTodasAsFaturasPorAssinatura = new StaticResourceCalloutMock();
         mockConsultarTodasAsFaturasPorAssinatura.setStaticResource('GetConsultarTodasAsFaturasPorAssinaturaResource');
         multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=subscription_id=566857+AND+status!=canceled&per_page=50', mockConsultarTodasAsFaturasPorAssinatura);

         StaticResourceCalloutMock mockObterPeriodosFuturos = new StaticResourceCalloutMock();
         mockObterPeriodosFuturos.setStaticResource('GetObterPeriodosFuturosResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id%3A566857+AND+start_at%3E%3D2026-09-01', mockObterPeriodosFuturos);

         StaticResourceCalloutMock mockObterUsosPorPeriodoResource = new StaticResourceCalloutMock();
         mockObterUsosPorPeriodoResource.setStaticResource('GetObterUsosPorPeriodoResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods/20097797/usages', mockObterUsosPorPeriodoResource);

         StaticResourceCalloutMock mockObterUsosPorPeriodoFaturadoResource = new StaticResourceCalloutMock();
         mockObterUsosPorPeriodoFaturadoResource.setStaticResource('GetObterUsosPorPeriodoFaturadoResource');
         multiStaticMock.addRequestMock('callout:Vindi/periods/19517653/usages', mockObterUsosPorPeriodoFaturadoResource);

         StaticResourceCalloutMock mockObterPeriodoNaoFaturado = new StaticResourceCalloutMock();
         mockObterPeriodoNaoFaturado.setStaticResource('GetConsultaPeriodosVindi');
         multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=566857&sort_by=cycle&sort_order=desc', mockObterPeriodoNaoFaturado);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
         
         Test.setMock(HttpCalloutMock.class, multiStaticMock);
 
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
 
         System.assert(flowOutputs != null);
         System.assert(flowOutputs.size() > 0);
         System.assert(flowOutputs[0] != null);
     }
 
     @isTest
     public static void cenarioExcecaoTest() {
         StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
         mock.setStaticResource('GetProductItemSubscriptionResource');
         Test.setMock(HttpCalloutMock.class, mock);
 
         Account conta = TestUtils.obterPrimeiraContaEncontrada();
         SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
         Product2 produto = [SELECT Id, Name, IdVindi__c FROM Product2 LIMIT 1];
 
         List<CalculoValoresAssinaturaController.FlowInputs> listFlowInputs = new List<CalculoValoresAssinaturaController.FlowInputs>();
         CalculoValoresAssinaturaController.FlowInputs flowInputs = new CalculoValoresAssinaturaController.FlowInputs();
         flowInputs.assinaturaId = assinatura.Id;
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