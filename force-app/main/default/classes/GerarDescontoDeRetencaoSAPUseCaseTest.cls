@isTest 
public class GerarDescontoDeRetencaoSAPUseCaseTest {

    @TestSetup 
    static void setup(){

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
                           linhaBasico.DocEntry__c = '5017153';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, basico, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaBasico.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = linhaBasico.Id;
        assinaturaAtual.SBQQ__Quantity__c = 8;
        insert assinaturaAtual;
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
        request.Name = 'CriarPagamentosRecebidosSAP';
        request.Endpoint__c = '/IncomingPayments';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ConsultarParcelaSAP';
        request.Endpoint__c = '/Invoices';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;
    }


    @isTest
    static void criarDescontoRetencaoTest() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso parametros = new EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso();
        parametros.ciclosDescontados = 3.00;
        parametros.descontoAplicado = 10.00;
        parametros.cycles = 12;
        parametros.valorTotalDesconto = 500;
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockGetParcelaSAP = new StaticResourceCalloutMock();
        mockGetParcelaSAP.setStaticResource('GetParcelaoComParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices(5017153)', mockGetParcelaSAP);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new GerarDescontoDeRetencaoSAPUseCase(assinatura, log, parametros).iniciar();
        log.salvar();
        Test.stopTest();
         
        List<Log__c> logs = [SELECT Id, Excecao__c, Codigo_Resposta__c FROM Log__c WHERE Tipo__c !=: LogTipo.EXCECAO];
        List<Log__c> logsException = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assertEquals(3, logs.size());
        System.assertEquals(0, logsException.size());
    }
}