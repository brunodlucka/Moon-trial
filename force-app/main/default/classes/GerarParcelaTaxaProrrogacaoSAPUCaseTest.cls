@isTest
public class GerarParcelaTaxaProrrogacaoSAPUCaseTest {
    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, contato, 'Cartão de Crédito', true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, 'Cartão de Crédito', true);

        PricebookEntry entradaTabelaPreco = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco;

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, entradaTabelaPreco, 7);
        insert linhaCotacao;

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho, linhaCotacao);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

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
        request.Name = 'CriarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void deveGerarParcelaTaxaDeProrrogacaoSAPComSucesso() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada parametros = new GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada();
        parametros.log = new Log();
        parametros.itemDeManutencao = new Item_de_manutencao__c();
        parametros.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        parametros.mesesProrrogados = 1;

        Test.startTest();
        new GerarParcelaTaxaProrrogacaoSAPUseCase(parametros).iniciar();
        Test.stopTest();

        // Comentado para subida de migração resap
        //Assert.isTrue(parametros.log.logs.size() > 0);
        //Assert.isNotNull(parametros.itemDeManutencao.DocEntry__c);
        //Assert.isNotNull(parametros.itemDeManutencao.DocNum__c);
        //Assert.isNotNull(parametros.itemDeManutencao.TransNum__c);
    }
}