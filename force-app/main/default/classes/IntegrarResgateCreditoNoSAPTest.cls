@isTest
public class IntegrarResgateCreditoNoSAPTest {
    @TestSetup
    static void makeData(){
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();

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
        request.name = 'ConsultarParcelinhasSAP';
        request.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = ReconciliacaoSAPCallOutFixtures.criarParametroReconciliacaoSAP();
        requests.add(request);

        insert requests;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        
        Product2 multa = TestUtils.criarProdutoMulta();

        List<Product2> listaProdutos = new List<Product2>{basico, multa};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, multa, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        				   linhaBasico.SBQQ__Renewal__c = false;
        				   linhaBasico.SBQQ__Existing__c = false;
                           linhaBasico.DocEntry__c = '123123';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico};
        insert assinaturas;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        
        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, 500);
        carta.Conta__c = conta.Id;
        carta.DocEntry_SAP__c = '123123';
        carta.TransNum_SAP__c = '234234';
        insert carta;
        
        Resgate__c resgate = TestUtils.criarResgate(carta);
        insert resgate;

        Item_de_manutencao__c item = new Item_de_manutencao__c();
        item.Conta__c = conta.Id;
        item.Assinatura__c = assinaturas[0].Id;
        item.RecordTypeId = ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE;
        item.CiclosTotais__c = 1;
        item.ValorTotal__c = 300;
        item.Valor__c = 300;
        item.DocEntry__c = '123123';
        item.TransNum__c = '234234';
        insert item;

        ResgateDeCreditoFactory.Parametros parametros = new ResgateDeCreditoFactory.Parametros();
        parametros.cartaCredito = carta;
        parametros.resgate = resgate;
        parametros.valorResgatado = 100;

        Resgate_de_Credito__c resgateDeCredito = new ResgateDeCreditoFactory(parametros).criarResgateDeCredito();
        resgateDeCredito.RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE;
        resgateDeCredito.ItemDeManutencaoAbatimento__c = item.Id;
        resgateDeCredito.ItemDeManutencao__c = item.Id;
        insert resgateDeCredito;
    }

    @IsTest
    static void testeViaBatch(){
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockReconciliacao = new StaticResourceCalloutMock();
        mockReconciliacao.setStaticResource('PostReconciliacaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/InternalReconciliations', mockReconciliacao);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123', mockParcelinhas);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        Test.startTest();
            Database.executeBatch(new BatchIntegrarResgateCreditoNoSAP());
        Test.stopTest();
        
    }
}