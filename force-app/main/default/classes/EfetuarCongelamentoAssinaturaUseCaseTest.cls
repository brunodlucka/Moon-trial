@isTest
public class EfetuarCongelamentoAssinaturaUseCaseTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItemAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Request_Parameters__c request1 = new Request_Parameters__c();
        request1.Name = 'LoginSAP';
        request1.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/Login';
        request1.Content_Type__c = 'Application/json';
        request1.Method__c = 'POST';
        request1.TimeOut__c = 20000;
        request1.UserName_Login_SAP__c = 'SBOMONTREAL';
        request1.Password_Login_SAP__c = 'Jarvis';
        request1.Company_DB_Login_SAP__c = 'J@rv15@GM';
        insert request1;

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.name = 'AtualizarProdutoNaAssinaturaVindi';
        request2.Endpoint__c = '/product_items';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'PUT';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        insert request2;

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.name = 'AdicionarDescontoNaAssinaturaVindi';
        request3.Endpoint__c = '/discounts';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'POST';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';
        insert request3;

        Request_Parameters__c request4 = new Request_Parameters__c();
        request4.name = 'ConsultaAssinaturaVindi';
        request4.Endpoint__c = '/subscriptions/';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'GET';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';
        insert request4;

        Request_Parameters__c request5 = new Request_Parameters__c();
        request5.name = 'ConsultarParcelinhasSAP';
        request5.Endpoint__c = '/SQLQueries(\'sqlParcelas\')/List';
        request5.Content_Type__c = 'Application/json';
        request5.Method__c = 'GET';
        request5.TimeOut__c = 20000;
        request5.Named_Credential__c = 'SAP';
        insert request5;

        Request_Parameters__c request6 = new Request_Parameters__c ();
        request6.Name = 'ConsultarPeriodosVindi';
        request6.Endpoint__c = '/periods';
        request6.Content_Type__c = 'Application/json';
        request6.Method__c = 'GET';
        request6.TimeOut__c = 20000;
        request6.Named_Credential__c = 'Vindi';
        insert request6;

        Account conta = TestUtils.criarConta(true);

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, true);

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, true);

        Id catalogoId = Test.getStandardPricebookId();

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pb = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);
        insert pb;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pb , DIARIAS);
        linhaCotacao.IdVindiItemAssinatura__c = '872082';
        linhaCotacao.DocEntry__c = '123123';
        insert linhaCotacao;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contrato = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoId);

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contrato, linhaCotacao);
        assinatura.SBQQ__OriginalQuoteLine__r = linhaCotacao;
        insert assinatura;

        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        TestUtils.criarCaso(true, conta, contato, assunto, assinatura);
    }

    @isTest
    public static void EfetuarCongelamentoAssinaturaUseCaseTest(){

        EfetuarCongelamentoAssinaturaUseCase.Request request = new EfetuarCongelamentoAssinaturaUseCase.Request();
        EfetuarCongelamentoAssinaturaUseCase.Parcelinha parcelinha = new EfetuarCongelamentoAssinaturaUseCase.Parcelinha();
        parcelinha.InstallmentId = '123456';
        parcelinha.U_DueDate = Date.today();
        List<EfetuarCongelamentoAssinaturaUseCase.Parcelinha> parcelinhas = new List<EfetuarCongelamentoAssinaturaUseCase.Parcelinha>();
        parcelinhas.add(parcelinha);
        request.DocumentInstallments = parcelinhas;

        String idVindi = [SELECT Id_Assinatura_Vindi__c FROM Account LIMIT 1].Id_Assinatura_Vindi__c;

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
		multiStaticMock.validarOrdemChamada();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login{1}', mockLogin);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+idVindi+'{1}', mockAssinatura);

        StaticResourceCalloutMock putProduct1 = new StaticResourceCalloutMock();
        putProduct1.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/872082{1}', putProduct1);
        
        StaticResourceCalloutMock getProduct = new StaticResourceCalloutMock();
        getProduct.setStaticResource('GetProductItemResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/872082{2}', getProduct);
        
        StaticResourceCalloutMock putProduct = new StaticResourceCalloutMock();
        putProduct.setStaticResource('PutProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items/872082{3}', putProduct);
        
        StaticResourceCalloutMock postDicount = new StaticResourceCalloutMock();
        postDicount.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts{4}', postDicount);

        StaticResourceCalloutMock mockParcelinhas = new StaticResourceCalloutMock();
        mockParcelinhas.setStaticResource('GetParcelinhasSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'sqlParcelas\')/List?docEntry=123123{2}', mockParcelinhas);

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + idVindi + '&sort_by=cycle&sort_order=desc&per_page=1', mockPeriodo);
        
		Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        EfetuarCongelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCongelamentoAssinaturaUseCase.ParametrosProcesso();
        parametros.idCaso = TestUtils.obterPrimeiroCasoEncontrado().Id;
        parametros.idsAssinatura = new List<String>{TestUtils.obterPrimeiraAssinaturaEncontrada().Id};
        parametros.quantidadeDeMesesParaCongelamento = 2;
        
        Test.startTest();
        new EfetuarCongelamentoAssinaturaUseCase().executar(parametros);
        Test.stopTest();
        
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        System.assertEquals(2, contrato.Meses_de_congelamento__c);
        System.assertEquals(Date.today(), contrato.Data_inicio_congelamento__c);
        
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        System.assertEquals(CasePickListsValues.FINALIZADO, caso.Status);
        System.assertEquals(contrato.Id, caso.Contrato_filho_congelado__c);
    }
}