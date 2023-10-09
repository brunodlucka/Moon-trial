@isTest
public class ApropriacaoAtivosExpiradosUseCaseTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        linha.IdVindiItemAssinatura__c = '799523';
        insert linha;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);
        
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linha);        

        Asset ativoExpirado = TestUtils.criarAtivo(false, conta, produto, assinatura);
        ativoExpirado.Status = AssetPickListsValues.EXPIRADO;
        ativoExpirado.Data_Validade_Fim__c = Date.today().addDays(-10);
        insert ativoExpirado;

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
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'AtualizarAssinaturaSap';
        request.Endpoint__c = '/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PATCH';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveRealizarApropriacaoDeAtivosExpiradosComSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockPV = new StaticResourceCalloutMock();
        mockPV.setStaticResource('PostPedidoVendaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Orders', mockPV);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        StaticResourceCalloutMock mockConsultaAssinaturaSap = new StaticResourceCalloutMock();
        mockConsultaAssinaturaSap.setStaticResource('GetAssinaturaSapResource');
        multiStaticMock.addRequestMock('callout:SAP/BlanketAgreements(621079)', mockConsultaAssinaturaSap);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        new ApropriacaoAtivosExpiradosUseCase(assinatura).executar();
        Test.stopTest();

        SBQQ__Subscription__c assinaturaAposApropriacao = obterAssinaturaAposApropriacao();

        Assert.isNotNull(assinaturaAposApropriacao, 'Deve ter retornado a assinatura');

        Assert.isTrue(String.isNotEmpty(assinaturaAposApropriacao.DocEntryPV__c), 'O DocEntryPV deve estar preenchido');
        Assert.isTrue(String.isNotEmpty(assinaturaAposApropriacao.DocNumPV__c), 'O DocNumPV deve estar preenchido');
        Assert.isTrue(String.isNotEmpty(assinaturaAposApropriacao.DocEntryReceita__c), 'O DocEntryReceita deve estar preenchido');
        Assert.isTrue(String.isNotEmpty(assinaturaAposApropriacao.DocNumReceita__c), 'O DocNumReceita deve estar preenchido');
        Assert.isTrue(String.isNotEmpty(assinaturaAposApropriacao.DocEntryFechamento__c), 'O DocEntryFechamento deve estar preenchido');
        Assert.isTrue(String.isNotEmpty(assinaturaAposApropriacao.DocNumFechamento__c), 'O DocNumFechamento deve estar preenchido');

        Assert.isTrue(assinaturaAposApropriacao.DataDaApropriacao__c == Date.today());
    }

    @isTest
    public static void deveFalharOProcessoDeApropriacaoPorFaltaDeAtivosExpiradosTest() {
        List<Asset> ativosExpirados = [SELECT Id FROM Asset WHERE Status =: AssetPickListsValues.EXPIRADO];
        delete ativosExpirados;

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        new ApropriacaoAtivosExpiradosUseCase(assinatura).executar();
        Test.stopTest();

        Log__c logException = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];

        Assert.isTrue(logException != null, 'Deve ter retornado 1 registro de Log de exceção');
        Assert.isTrue(logException.Excecao__c.contains('Não foram encontrados ativos expirados para serem apropriados.'));
    }

    private static SBQQ__Subscription__c obterAssinaturaAposApropriacao() {
        return [SELECT 
                    Id, 
                    DocEntryPV__c, 
                    DocNumPV__c, 
                    DocEntryReceita__c, 
                    DocNumReceita__c, 
                    DocEntryFechamento__c, 
                    DocNumFechamento__c, 
                    DataDaApropriacao__c 
                FROM SBQQ__Subscription__c LIMIT 1];
    }
}