@isTest
public class DiariasExpiradasIntegracaoSAPUseCaseTest {
    
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(false);
        conta.Limite_de_Credito__c = 500000;
        conta.Data_Ulitma_Analise_Credito__c = Date.today();
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        basico.IdVindi__c = '172758';
        insert basico;

        Pricebook2 catalogoRenovacao = new Pricebook2();
        catalogoRenovacao.Name = 'Renovação';
        catalogoRenovacao.IsActive = true;
        insert catalogoRenovacao;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        PricebookEntry entradaRenovacao = TestUtils.criarPricebookEntry(catalogoRenovacao.Id, basico, 310.90);
        insert new List<PricebookEntry>{entradaPadrao, entradaRenovacao};

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaRenovacao, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoRenovacao.Id, quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));

        for (Asset ativo : ativos) {
            ativo.Status = AssetPickListsValues.DISPONIVEL;
            ativo.Data_Validade_Fim__c = Date.today().addDays(-1);
            ativo.ValorLiquidoDiaria__c = 100;
        }
        
        insert ativos;

        TriggerFlow__c resgateTrigger = new TriggerFlow__c();
        resgateTrigger.Resgate_Trigger__c = true;
        insert resgateTrigger;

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

        insert requests;
    }

    @isTest 
    public static void executarTeste(){

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockPV = new StaticResourceCalloutMock();
        mockPV.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockPV);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
            ExpirarDiariasVencidasScheduler batchInstance = new ExpirarDiariasVencidasScheduler();
            Database.executeBatch(batchInstance);
        Test.stopTest();
    }
}