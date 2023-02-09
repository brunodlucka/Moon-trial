@isTest
public class GerarPedidosSAPUseCaseTest {

    @TestSetup
    public static void criarDadosTesteConsulta() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        completo.Valor_Maximo__c = 271.26;
        Product2 produtoConversao = TestUtils.criarProdutoTaxaDeConversao();
        List<Product2> listaProdutos = new List<Product2>{basico, completo, produtoConversao};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, completo, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 10);
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linhaBasico, linhaCompleto};
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico, assCompleto};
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

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Resgate_Trigger__c = true;
        insert checkBoxTrigger;

        Empresa__c valorParametrizado = new Empresa__c();
        valorParametrizado.Name = 'CodigoParceiroPedidoCompra';
        valorParametrizado.Valor__c = 'C0001315';
        insert valorParametrizado;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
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
        request.Name = 'CriarPedidoVendaSAP';
        request.Endpoint__c = '/Orders';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request); 

        request = new Request_Parameters__c();
        request.Name = 'CriarPedidoCompraSAP';
        request.Endpoint__c = '/PurchaseOrders';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);
        insert requests;
    }

    private static Resgate__c criarResgateDeRessarcimento(Account conta, Case caso) {
        Resgate__c resgateRessarcido = TestUtils.criarResgate(false, conta, caso);
        resgateRessarcido.RecordTypeId = ConfiguracaoEmpresaUtils.RESSARCIMENTO_RT;
        resgateRessarcido.Credito_convertido__c = 2000;
        resgateRessarcido.Numero_da_nota_fiscal__c = '12345';
        return resgateRessarcido;
    }
    
    @isTest
    public static void resgateDeRessarcimentoConcluidoSucesso_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = criarResgateDeRessarcimento(conta, TestUtils.obterPrimeiroCasoEncontrado());
        insert resgate;
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        List<Asset> assets = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c, Price FROM Asset];
        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.DISPONIVEL;
            asset.Resgate__c = resgate.Id;
        }
        update assets;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoCompraSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        update resgate;
        Test.stopTest();

        resgate = TestUtils.obterPrimeiraRessarcimentoEncontrado();
        System.assertEquals(true, resgate.CriadoNoSAP__c);

        List<Log__c> logs = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SAP];
        System.assertEquals(3, logs.size(), 'Deveria ter 3 logs pois foram 2 pedidos de venda (um pra cada assinatura utilizada) e um pedido de compra para o resgate');
    }

    @isTest
    public static void resgateConcluidoDeveGerarPedidosDeCompraEVendaNoSap_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.criarResgate(true, conta, TestUtils.obterPrimeiroCasoEncontrado());
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        List<Asset> assets = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c, Price FROM Asset];
        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.CONVERTIDO;
            asset.Resgate__c = resgate.Id;
        }
        update assets;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoCompraSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        update resgate;
        Test.stopTest();

        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        System.assertEquals(true, resgate.CriadoNoSAP__c);

        List<Log__c> logs = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SAP];
        System.assertEquals(4, logs.size(), 'Deveria ter 4 logs pois foram duas integrações para cada uma das duas Assinaturas da Conta');
    }

    @isTest
    public static void pedidoDeVendaFailTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.criarResgate(true, conta, TestUtils.obterPrimeiroCasoEncontrado());
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        List<Asset> assets = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c, Price FROM Asset];
        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.CONVERTIDO;
            asset.Resgate__c = resgate.Id;
        }
        update assets;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoSAPFailResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoCompraSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        update resgate;
        Test.stopTest();
        System.debug('JJ:' + [SELECT Id, Name, Excecao__c FROM Log__c]);
        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        System.assertEquals(false, resgate.CriadoNoSAP__c);

        List<Log__c> logs = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SAP];
        System.assertEquals(1, logs.size(), 'Deveria ter somente um log pois o processo é abortado quando a primeira integração não retorna sucesso');
    }

    @isTest
    public static void pedidoDeCompraFailTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.criarResgate(true, conta, TestUtils.obterPrimeiroCasoEncontrado());
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        List<Asset> assets = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c, Price FROM Asset];
        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.CONVERTIDO;
            asset.Resgate__c = resgate.Id;
        }
        update assets;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoSAPFailResource');
        mockCompra.setStatusCode(400);
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        update resgate;
        Test.stopTest();

        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        System.assertEquals(false, resgate.CriadoNoSAP__c);

        List<Log__c> logs = [SELECT Id, Name, Tipo__c, Codigo_Resposta__c, Dados_Requisicao__c, Dados_Resposta__c 
                                    FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SAP];

        Integer numLogsErros = 0;
        Integer numLogsSucesso = 0; 
        for(Log__c l : logs) {
            if(l.Codigo_Resposta__c == String.valueOf(400)) {
                numLogsErros++;
            }
            else {
                numLogsSucesso++;
            }
        }
        System.assertEquals(2, logs.size(), 'Deveriam ter 2 logs no total');
        System.assertEquals(1, numLogsErros, 'Deveria ter 1 log de erro');
        System.assertEquals(1, numLogsSucesso, 'Deveria ter 1 log de sucesso');
    }

    @isTest 
    public static void massTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        List<Resgate__c> resgates = new List<Resgate__c>();

        for(Integer i=1; i<=2; i++) {
            Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
            resgates.add(resgate);
        }
        insert resgates;
        System.debug('resgates ANTES EDU ' + resgates);

        SBQQ__Subscription__c assBasico = [SELECT Id, Name, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c
                                            WHERE SBQQ__Product__r.ProductCode = 'BASICODUPLO'];

        SBQQ__Subscription__c assCompleto = [SELECT Id, Name, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__NetPrice__c
                                            FROM SBQQ__Subscription__c
                                            WHERE SBQQ__Product__r.ProductCode = 'COMPLETODUPLO'];

        List<Asset> assetsBasico = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c, Price 
                                        FROM Asset
                                        WHERE SBQQ__CurrentSubscription__c =: assBasico.Id LIMIT 5];

        List<Asset> assetsCompleto = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c, Price 
                                        FROM Asset
                                        WHERE SBQQ__CurrentSubscription__c =: assCompleto.Id LIMIT 5];

        for(Asset assetBasico : assetsBasico) {
            assetBasico.Status = AssetPickListsValues.CONVERTIDO;
            assetBasico.Resgate__c = resgates[0].Id;
        }
        update assetsBasico;

        for(Asset assetCompleto : assetsCompleto) {
            assetCompleto.Status = AssetPickListsValues.CONVERTIDO;
            assetCompleto.Resgate__c = resgates[1].Id;
        }
        update assetsCompleto;

        assetsBasico = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c, Price 
                        FROM Asset
                        WHERE SBQQ__CurrentSubscription__c =: assBasico.Id AND Resgate__c = null];

        assetsCompleto = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c, Price
                            FROM Asset
                            WHERE SBQQ__CurrentSubscription__c =: assCompleto.Id AND Resgate__c = null];

        for(Asset assetBasico : assetsBasico) {
            assetBasico.Status = AssetPickListsValues.CONVERTIDO;
            assetBasico.Resgate__c = resgates[1].Id;
        }
        update assetsBasico;

        for(Asset assetCompleto : assetsCompleto) {
            assetCompleto.Status = AssetPickListsValues.CONVERTIDO;
            assetCompleto.Resgate__c = resgates[0].Id;
        }
        update assetsCompleto;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockVenda = new StaticResourceCalloutMock();
        mockVenda.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockVenda);

        StaticResourceCalloutMock mockCompra = new StaticResourceCalloutMock();
        mockCompra.setStaticResource('PostPedidoCompraSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/PurchaseOrders', mockCompra);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        for(Resgate__c resgate : resgates) {
            resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        }

        update resgates;
        Test.stopTest();

        resgates = [SELECT Id, Name, CriadoNoSAP__c, RecordTypeId FROM Resgate__c WHERE RecordTypeId =: caso.RecordTypeId];
        System.debug('resgates EDU ' + resgates);
        for(Resgate__c resgate : resgates) {
            System.assertEquals(true, resgate.CriadoNoSAP__c, 'Todos os resgates deveriam ter sido criados no SAP');
        }

        List<Log__c> logs = [SELECT Id, Name, Tipo__c, Endpoint__c, Resgate__c FROM Log__c WHERE Tipo__c =: LogTipo.INTEGRACAO_SAP];
        System.assertEquals(8, logs.size(), 'Deveria ter 8 logs pois foram duas integrações para cada uma das duas Assinaturas da Conta e 2 Resgates na trigger');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.criarResgate(true, conta, TestUtils.obterPrimeiroCasoEncontrado());
        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(true, resgate);

        Product2 produto = [SELECT Id, Name, ProductCode, IdSAP__c FROM Product2 WHERE ProductCode =: 'BASICODUPLO'];
        delete produto;

        List<Asset> assets = [SELECT Id, AccountId FROM Asset];
        delete assets;

        List<SBQQ__Subscription__c> assinaturas = [SELECT Id, Name FROM SBQQ__Subscription__c];
        delete assinaturas;

        Test.startTest();
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        update resgate;
        Test.stopTest();

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.assert(log != null);
    }
}