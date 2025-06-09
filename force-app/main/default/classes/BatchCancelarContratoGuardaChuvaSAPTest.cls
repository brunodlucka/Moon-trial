@isTest 
public class BatchCancelarContratoGuardaChuvaSAPTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.SBQQ__SortOrder__c = 1;
        insert produto;

        Id priceBookId = Test.getStandardPricebookId();
        
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, priceBookId);

        PriceBookEntry entradaProduto = TestUtils.criarPricebookEntry(priceBookId, produto, 200);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.DEBITO_CONTA, true);
        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(cotacao, produto, entradaProduto, 7);
        linha.SBQQ__Number__c = 1;
		insert linha;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_externo__c = 'AS-0018';
        assunto.Name = 'Cancelamento de plano';
        insert assunto;

        Case caso = TestUtils.criarCaso(false, conta, contato, assunto);
        caso.Status = 'Finalizado';
        caso.Assunto__c = assunto.Id;
        insert caso;

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linha);
        assinatura.Caso_de_cancelamento__c = caso.Id;
        assinatura.Status__c = SubscriptionPickListsValues.CANCELADO_POR_MIGRACAO;
        insert assinatura;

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
    public static void testBatch(){

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLoginSap = new StaticResourceCalloutMock();
        mockLoginSap.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLoginSap);

        StaticResourceCalloutMock mockConsultaPedidoSap = new StaticResourceCalloutMock();
        mockConsultaPedidoSap.setStaticResource('GetPedidosVendaSapVazioResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\''+conta.Id_SAP__c+'\'', mockConsultaPedidoSap);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(621079)', mockConsultaAssinaturaSap);
        
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Contract contrato = [SELECT Id FROM Contract LIMIT 1];

        Contract contratoParaAtualizar = new Contract(Id = contrato.Id);
                 contratoParaAtualizar.ImpossibilidadeDeCancelamentoSAP__c = true;
                 contratoParaAtualizar.Status = ContratoFilhoPickListsValues.CANCELADO;
                 contratoParaAtualizar.Data_de_cancelamento__c = Date.today().addDays(-20);

        update contratoParaAtualizar;

        Test.startTest();
            BatchCancelarContratoGuardaChuvaSAP batchInstance = new BatchCancelarContratoGuardaChuvaSAP();
            Database.executeBatch(batchInstance);
        Test.stopTest();

    }
}