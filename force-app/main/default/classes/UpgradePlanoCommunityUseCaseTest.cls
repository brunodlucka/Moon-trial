@isTest
public class UpgradePlanoCommunityUseCaseTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(false);
        conta.Limite_de_Credito__c = 1000;
        conta.Limite_de_Credito_Utilizado__c = 0;
        conta.Data_Ulitma_Analise_Credito__c = Date.today().addYears(1);
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity oportunidade = TestUtils.criarOportunidade(conta, 'Cartão de Crédito', false);
        oportunidade.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
        oportunidade.StageName = OpportunityPickListsValues.FECHADOGANHO;
        insert oportunidade;

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, 'Cartão de Crédito', true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pbeAtual = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert pbeAtual;

        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbeAtual, 7);
        insert quoteLine;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produto, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLine.Id;
        assinaturaAtual.DiariasNaoUtilizadas__c = 7;
        insert assinaturaAtual;

        oportunidade.Assinatura_para_Upgrade__c = assinaturaAtual.Id;
        update oportunidade;

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'UpgradePlano';
        request.Endpoint__c = '/services/apexrest/v1/upgrade-plano-community';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        requests.add(request);

        request = new Request_Parameters__c ();
        request.Name = 'ObterTokenOrgComunidade';
        request.Endpoint__c = 'https://test.salesforce.com/services/oauth2/token';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Client_ID__c = 'id';
        request.Client_Secret__c = 'secret';
        request.Username__c = 'username';
        request.Password__c = 'password';
        requests.add(request);

        insert requests;
    }

    @isTest 
    public static void deveRealizarExecUpgradeDePlanoComSucessoTest() {
        Product2 produtoUp = TestUtils.criarProdutoCompletoDuplo();
        insert produtoUp;
        
        PricebookEntry pbeUp = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoUp, 300);
        insert pbeUp;

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        UpgradePlanoCommunityParametros parametros = new UpgradePlanoCommunityParametros();
        parametros.assinaturaId = assinatura.Id;
        parametros.novoPlanoId = pbeUp.Id;
        parametros.contaId = assinatura.SBQQ__Account__c;
        parametros.credito = 100;
        parametros.totalCiclos = 12;
        parametros.cicloAtual = 1;
        parametros.mensalidadePlanoUpgrade = 0;

        Test.startTest();
        UpgradePlanoCommunityUseCase useCase = new UpgradePlanoCommunityUseCase(parametros);
        useCase.executar();
        Test.stopTest();

        Protocolo__c protocoloUp = [SELECT Id FROM Protocolo__c LIMIT 1];
        Case casoUp = [SELECT Id FROM Case LIMIT 1];
        Opportunity opUp = [SELECT Id FROM Opportunity WHERE Origem_da_Oportunidade__c =: OpportunityPickListsValues.COMUNIDADE LIMIT 1];
        SBQQ__Quote__c cotacaoUp = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c =: QuotePickListsValues.UPGRADE LIMIT 1];
        SBQQ__QuoteLine__c linhaCotacaoUp = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: cotacaoUp.Id LIMIT 1];

        Assert.isNotNull(protocoloUp, 'O protocolo de upgrade deve ter sido criado');
        Assert.isNotNull(casoUp, 'O caso de upgrade deve ter sido criado');
        Assert.isNotNull(opUp, 'A oportunidade de upgrade deve ter sido criada');
        Assert.isNotNull(cotacaoUp, 'A cotação de upgrade deve ter sido criada');
        Assert.isNotNull(linhaCotacaoUp, 'A linha de cotação de upgrade deve ter sido criada');
    }

    @isTest
    public static void deveRealizarChamadaDaIntegracaoPeloCalloutComSucesso() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);
        
        StaticResourceCalloutMock upgradePlanoMock = new StaticResourceCalloutMock();
        upgradePlanoMock.setStaticResource('UpgradePlanoResource');
        upgradePlanoMock.setStatusCode(200);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/upgrade-plano-community', upgradePlanoMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Product2 produtoUp = TestUtils.criarProdutoCompletoDuplo();
        insert produtoUp;
        
        PricebookEntry pbeUp = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoUp, 300);
        insert pbeUp;

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        UpgradePlanoCommunityParametros parametros = new UpgradePlanoCommunityParametros();
        parametros.assinaturaId = assinatura.Id;
        parametros.novoPlanoId = pbeUp.Id;
        parametros.contaId = assinatura.SBQQ__Account__c;
        parametros.credito = 100;
        parametros.totalCiclos = 12;
        parametros.cicloAtual = 1;
        parametros.mensalidadePlanoUpgrade = 0;

        Test.startTest();
        UpgradePlanoCommunityUseCase useCase = new UpgradePlanoCommunityUseCase(parametros);
        String response = useCase.iniciarProcessosPorIntegracao();
        Test.stopTest();

        Assert.isNotNull(response, 'O response deve estar preenchido');
    }
    
    @isTest
    public static void deveRealizarChamadaDaIntegracaoPeloCalloutComFalha() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);
        
        StaticResourceCalloutMock upgradePlanoMock = new StaticResourceCalloutMock();
        upgradePlanoMock.setStaticResource('UpgradePlanoResource');
        upgradePlanoMock.setStatusCode(500);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/upgrade-plano-community', upgradePlanoMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        UpgradePlanoCommunityParametros parametros = new UpgradePlanoCommunityParametros();
        parametros.assinaturaId = '';
        parametros.novoPlanoId = '';
        parametros.contaId = conta.Id;
        parametros.credito = 0;
        parametros.totalCiclos = 0;
        parametros.cicloAtual = 0;
        parametros.mensalidadePlanoUpgrade = 0;

        Test.startTest();
        UpgradePlanoCommunityUseCase useCase = new UpgradePlanoCommunityUseCase(parametros);
        String response = useCase.iniciarProcessosPorIntegracao();
        Test.stopTest();

        Assert.areEqual('ERRO', response, 'O response deve voltar com ERRO');
    }
}