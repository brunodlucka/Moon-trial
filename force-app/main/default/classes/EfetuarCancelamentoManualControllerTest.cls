@isTest
public class EfetuarCancelamentoManualControllerTest {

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
        
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(quote, prod, pbe, 2);
		quoteLine.IdVindiItemAssinatura__c = '844033';
        insert quoteLine;
        
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho, quoteLine);

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        ativos.add(TestUtils.criarAtivo(false, acc, prod, sub));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto, sub);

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

        insert requests;
    }

    @isTest 
    static void cancelarAssinaturaSapPendenteTest(){
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Ativo__c = true;
        assunto.Name = 'Pedido de Cancelamento Pendente';
        assunto.Segmentacao_URA__c = 'Central de atendimento';
        assunto.Nivel_de_atendimento__c = '2º Nível';
        assunto.Status_inicial__c = 'Novo';
        assunto.Id_externo__c = 'AS-0084';
        insert assunto;

        EfetuarCancelamentoManualAssController.FlowInputs inputs = new EfetuarCancelamentoManualAssController.FlowInputs();
        inputs.casoId = TestUtils.obterPrimeiroCasoEncontrado().id;

        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        acc.Type = AccountPickListsValues.CLIENTE;
        update acc;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+acc.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(999999)', mockConsultaAssinaturaSap);
        

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        Test.startTest();
        List<EfetuarCancelamentoManualAssController.FlowOutputs> flowOutputs = EfetuarCancelamentoManualAssController.consultaAdimplencia(new List<EfetuarCancelamentoManualAssController.FlowInputs>{inputs});
        Test.stopTest();

        system.assertEquals(flowOutputs.size(), 1);

    }

    @isTest
    static void cenarioExcecaoTest() {
        Product2 prod = [SELECT id FROM Product2 LIMIT 1];
        Contract filho = TestUtils.obterPrimeiroContratoEncontrado();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho);

        EfetuarCancelamentoManualAssController.FlowInputs inputs = new EfetuarCancelamentoManualAssController.FlowInputs();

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

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        EfetuarCancelamentoManualAssController.consultaAdimplencia(new List<EfetuarCancelamentoManualAssController.FlowInputs>{inputs});
        Test.stopTest();

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];

        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}