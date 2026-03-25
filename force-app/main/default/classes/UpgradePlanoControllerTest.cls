@isTest
public class UpgradePlanoControllerTest {
    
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
        quoteLine.IdVindiItemAssinaturaDesconto__c = '9006279';
        insert quoteLine;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produto, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLine.Id;
        assinaturaAtual.DiariasUtilizadas__c = 0;
        assinaturaAtual.DiariasNaoUtilizadas__c = 7;
        insert assinaturaAtual;

        oportunidade.Assinatura_para_Upgrade__c = assinaturaAtual.Id;
        update oportunidade;

        TestUtils.criarAssunto('Upgrade de Plano', 'AS-0003', 'SAC', true);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'UpgradePlano';
        request.Endpoint__c = '/services/apexrest/v1/upgrade-plano-comunidade';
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
    public static void deveRealizarChamadaPOSTNaApiDeUpgradeComSucesso() {
        Product2 produtoUp = TestUtils.criarProdutoCompletoDuplo();
        insert produtoUp;
        
        PricebookEntry pbeUp = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoUp, 300);
        insert pbeUp;

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        UpgradePlanoAbstract.UpgradePlanoParametros parametros = new UpgradePlanoAbstract.UpgradePlanoParametros();
        parametros.assinaturaId = assinatura.Id;
        parametros.novoPlanoId = pbeUp.Id;
        parametros.contaId = assinatura.SBQQ__Account__c;
        parametros.credito = 100;
        parametros.totalCiclos = 12;
        parametros.cicloAtual = 1;
        parametros.mensalidadePlanoUpgrade = 0;
        parametros.quantidadeDiariasUpgrade = 7;
        parametros.diariasRestantesContratadasDoPlanoAtual = 7;

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/v1/upgrade-plano-comunidade';
        req.httpMethod = 'POST';
        
        String json = Json.serialize(parametros);
        req.requestBody = Blob.valueOf(json);

        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        UpgradePlanoController.upgrade();
        Test.stopTest();

        SBQQ__Quote__c cotacaoUpgrade = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c =: QuotePickListsValues.UPGRADE LIMIT 1];
        SBQQ__QuoteLine__c linhaPlanoAtualUpgrade = [SELECT Id, IdVindiItemAssinaturaDesconto__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Number__c = 1 AND SBQQ__Quote__c =: cotacaoUpgrade.Id LIMIT 1];

        Assert.areEqual(StatusCode.OK, RestUtil.obterCodigoDeStatusDaRespostaAtual(), 'O código HTTP da resposta deve ser 200 (OK)');
        Assert.areEqual(Blob.valueOf('FECHADO_GANHO'), RestContext.response.responseBody);
        Assert.areEqual('9006279', linhaPlanoAtualUpgrade.IdVindiItemAssinaturaDesconto__c, 'O desconto do cupom deve ser replicado para a nova linha de cotação');
    }

    @isTest
    public static void deveRealizarChamadaDeUpgradePeloFlowComSucesso() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock token = new StaticResourceCalloutMock();
        token.setStaticResource('TokenResource');
        multiStaticMock.addRequestMock('https://test.salesforce.com/services/oauth2/token?grant_type=password&client_id=id&client_secret=secret&username=username&password=password', token);
        
        StaticResourceCalloutMock upgradePlanoMock = new StaticResourceCalloutMock();
        upgradePlanoMock.setStaticResource('UpgradePlanoResource');
        upgradePlanoMock.setStatusCode(200);
        multiStaticMock.addRequestMock(Url.getOrgDomainUrl().toExternalForm() + '/services/apexrest/v1/upgrade-plano-comunidade', upgradePlanoMock);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        UpgradeAssinaturaModel model = new UpgradeAssinaturaModel();
        model.credito = 0;
        model.totalCiclos = 0;
        model.cicloAtual = 0;
        model.mensalidadePlanoUpgrade = 0;

        UpgradePlanoController.FlowInput flowInput = new UpgradePlanoController.FlowInput();
        flowInput.upgradeValores = model;

        Test.startTest();
        List<UpgradePlanoController.FlowOutput> flowOutputs = UpgradePlanoController.upgradeFlow(new List<UpgradePlanoController.FlowInput> { flowInput });
        Test.stopTest();

        Assert.isTrue(!flowOutputs.isEmpty(), 'A lista de output do flow deve estar preenchida');
    }
}