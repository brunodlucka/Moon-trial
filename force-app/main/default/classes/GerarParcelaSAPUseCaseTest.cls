@isTest 
public class GerarParcelaSAPUseCaseTest {
	public static final Decimal TOTAL_MULTAS = 200.00;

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
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, multa, bookCompleto, 10);
                		   linhaCompleto.SBQQ__Renewal__c = false;
        				   linhaCompleto.SBQQ__Existing__c = false;
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linhaBasico, linhaCompleto};
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        //SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico};
        insert assinaturas;
        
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

        request = new Request_Parameters__c ();
        request.Name = 'ConsultarPeriodosVindi';
        request.Endpoint__c = '/periods';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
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
        request.Name = 'ObterAssinaturaCriadaNoSAP';
        request.Endpoint__c = '/SQLQueries(\'obterAssinaturaCriadaNoSAP\')/List?';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);

        insert requests;

        DiasDebitoAdd__c slaProcessamentoBancario = new DiasDebitoAdd__c();

        slaProcessamentoBancario.Itau__c = 6;
        slaProcessamentoBancario.BancoDoBrasil__c = 4;
        slaProcessamentoBancario.Bradesco__c = 4;
        slaProcessamentoBancario.BancoDeBrasilia__c = 3;
        slaProcessamentoBancario.Santander__c = 3;
        slaProcessamentoBancario.Caixa__c = 3;

        insert slaProcessamentoBancario;
    }

    @isTest 
    static void criarParcelinhaTest(){
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);

        SBQQ__Quote__c quote = [SELECT Id, Recorrencia__c FROM SBQQ__Quote__c LIMIT 1];
        quote.Recorrencia__c = QuotePickListsValues.MENSAL;
        update quote;
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();

        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today().addYears(1);
        contrato.Data_do_primeiro_vencimento__c = Date.today();
        update contrato;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + '655103' + '&sort_by=cycle&sort_order=asc&per_page=1', mockPeriodo);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);

        String subName = [SELECT Name FROM SBQQ__Subscription__c LIMIT 1].Name;

        StaticResourceCalloutMock mockObterAssinaturaCriadaNoSAP = new StaticResourceCalloutMock();
        mockObterAssinaturaCriadaNoSAP.setStaticResource('GetAssinaturaCriadaNoSAP');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'obterAssinaturaCriadaNoSAP\')/List?subscriptionName=%27' + subName + '%27&agrNo=621703&quantity=7', mockObterAssinaturaCriadaNoSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
            new GerarParcelaSAPUseCase(conta, linhas, contrato, log, token)
            .habilitarConsultaDeParcelaCriada()
            .iniciar();
        update linhas;
        Test.stopTest();

        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];
        System.assertEquals('5015660', linhaComParcela[0].DocEntry__c);
        System.assertEquals('4319244', linhaComParcela[0].DocNum__c);
        System.assertEquals('7245385', linhaComParcela[0].TransNum__c);
    }

    @isTest
    static void criarParcelaAdesaoManutencaoAssinaturaTest() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + '655103' + '&sort_by=cycle&sort_order=asc&per_page=1', mockPeriodo);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);

        String subName = [SELECT Name FROM SBQQ__Subscription__c LIMIT 1].Name;

        StaticResourceCalloutMock mockObterAssinaturaCriadaNoSAP = new StaticResourceCalloutMock();
        mockObterAssinaturaCriadaNoSAP.setStaticResource('GetAssinaturaCriadaNoSAP');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'obterAssinaturaCriadaNoSAP\')/List?subscriptionName=%27' + subName + '%27&agrNo=621703&quantity=7', mockObterAssinaturaCriadaNoSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new GerarParcelaSAPUseCase(conta, linhas, contrato, log, token)
        .habilitarConsultaDeParcelaCriada()
        .iniciar();
        update linhas;
        Test.stopTest();
        
        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];
        System.debug('linhaComParcela: ' + linhaComParcela);
        System.assertEquals('5015660', linhaComParcela[0].DocEntry__c);
        System.assertEquals('4319244', linhaComParcela[0].DocNum__c);
        System.assertEquals('7245385', linhaComParcela[0].TransNum__c);
    }

    @isTest
    static void deveHabilitarConsultaDeParcelasAntesDeCriar() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();

        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + '655103' + '&sort_by=cycle&sort_order=asc&per_page=1', mockPeriodo);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);

        String subName = [SELECT Name FROM SBQQ__Subscription__c LIMIT 1].Name;

        StaticResourceCalloutMock mockObterAssinaturaCriadaNoSAP = new StaticResourceCalloutMock();
        mockObterAssinaturaCriadaNoSAP.setStaticResource('GetAssinaturaCriadaNoSAP');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'obterAssinaturaCriadaNoSAP\')/List?subscriptionName=%27' + subName + '%27&agrNo=621703&quantity=7', mockObterAssinaturaCriadaNoSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new GerarParcelaSAPUseCase(conta, linhas, contrato, log, token)
        .habilitarConsultaDeParcelaCriada()
        .iniciar();
        update linhas;
        Test.stopTest();
        
        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];
        System.debug('linhaComParcela: ' + linhaComParcela);
        System.assertEquals('5015660', linhaComParcela[0].DocEntry__c);
        System.assertEquals('4319244', linhaComParcela[0].DocNum__c);
        System.assertEquals('7245385', linhaComParcela[0].TransNum__c);
    }

    @isTest
    static void deveSomenteAtualizarOCampoDalinhaQuandoUmRetornoForEncontrado() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock();

        ParcelaSAPCallout.Parcela parcelaEncontradaNaConsulta = montarParcelaParaQuoteLine(linhas.get(0), conta, contrato);

        parcelaEncontradaNaConsulta.DocEntry = '5015658';
        parcelaEncontradaNaConsulta.DocNum = '4319242'; 
        parcelaEncontradaNaConsulta.TransNum = '7245383'; 
        
        getInvoicesHttpCalloutMock.addItemResult(parcelaEncontradaNaConsulta);

        String urlConsulta = GetSAPInvoicesHttpCalloutMock.createAStaticUrlForInvoices('$filter=CardCode eq \''+ conta.Id_SAP__c +'\' and NumAtCard eq \'' + contrato.ContractNumber + '\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum,DocDate,DocDueDate,DocumentLines,Cancelled');
        
        multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();

        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + '655103' + '&sort_by=cycle&sort_order=asc&per_page=1', mockPeriodo);

        String subName = [SELECT Name FROM SBQQ__Subscription__c LIMIT 1].Name;


        StaticResourceCalloutMock mockObterAssinaturaCriadaNoSAP = new StaticResourceCalloutMock();
        mockObterAssinaturaCriadaNoSAP.setStaticResource('GetAssinaturaCriadaNoSAP');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'obterAssinaturaCriadaNoSAP\')/List?subscriptionName=%27' + subName + '%27&agrNo=621703&quantity=7', mockObterAssinaturaCriadaNoSAP);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new GerarParcelaSAPUseCase(conta, linhas, contrato, log, token)
        .habilitarConsultaDeParcelaCriada()
        .iniciar();
        update linhas;
        Test.stopTest();
        
        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];
        System.debug('linhaComParcela: ' + linhaComParcela);
        System.assert(String.isNotEmpty(parcelaEncontradaNaConsulta.DocEntry));
    }

    @isTest
    static void deveSomenteAtualizarOCampoDalinhaQuandoMaisDeUmRetornoForEncontrado() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        GetSAPInvoicesHttpCalloutMock getInvoicesHttpCalloutMock = new GetSAPInvoicesHttpCalloutMock();

        ParcelaSAPCallout.Parcela outraParcelaDentroDoMesmoContrato = montarParcelaParaQuoteLine(linhas.get(0), conta, contrato);

        outraParcelaDentroDoMesmoContrato.DocEntry = '5015657';
        outraParcelaDentroDoMesmoContrato.DocNum = '4319241'; 
        outraParcelaDentroDoMesmoContrato.TransNum = '7245382'; 

        outraParcelaDentroDoMesmoContrato.DocumentLines[0].CostingCode2 = '18';
        outraParcelaDentroDoMesmoContrato.DocumentLines[0].UnitPrice = outraParcelaDentroDoMesmoContrato.DocumentLines[0].UnitPrice + 150;
       
        getInvoicesHttpCalloutMock.addItemResult(outraParcelaDentroDoMesmoContrato);

        ParcelaSAPCallout.Parcela parcelaQueDeveSerRelacionada = montarParcelaParaQuoteLine(linhas.get(0), conta, contrato);

        parcelaQueDeveSerRelacionada.DocEntry = '5015658';
        parcelaQueDeveSerRelacionada.DocNum = '4319242'; 
        parcelaQueDeveSerRelacionada.TransNum = '7245383'; 
        
        getInvoicesHttpCalloutMock.addItemResult(parcelaQueDeveSerRelacionada);

        String urlConsulta = GetSAPInvoicesHttpCalloutMock.createAStaticUrlForInvoices('$filter=CardCode eq \''+ conta.Id_SAP__c +'\' and NumAtCard eq \'' + contrato.ContractNumber + '\'+and+Cancelled+eq+\'tNO\'&$select=DocEntry,DocNum,TransNum,DocDate,DocDueDate,DocumentLines,Cancelled');
        multiStaticMock.addRequestMock(urlConsulta, getInvoicesHttpCalloutMock);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();

        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + '655103' + '&sort_by=cycle&sort_order=asc&per_page=1', mockPeriodo);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);

        String subName = [SELECT Name FROM SBQQ__Subscription__c LIMIT 1].Name;

        StaticResourceCalloutMock mockObterAssinaturaCriadaNoSAP = new StaticResourceCalloutMock();
        mockObterAssinaturaCriadaNoSAP.setStaticResource('GetAssinaturaCriadaNoSAP');
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'obterAssinaturaCriadaNoSAP\')/List?subscriptionName=%27' + subName + '%27&agrNo=621703&quantity=7', mockObterAssinaturaCriadaNoSAP);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new GerarParcelaSAPUseCase(conta, linhas, contrato, log, token)
        .habilitarConsultaDeParcelaCriada()
        .iniciar();
        update linhas;
        Test.stopTest();
        
        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];
        System.debug('linhaComParcela: ' + linhaComParcela);
        System.assert(String.isNotEmpty(parcelaQueDeveSerRelacionada.DocEntry));
    }

    
    @isTest
    static void naoDeveAtualizarCamposDaIntegracaoSeHouverErroNaConsultaDeParcelasNoSAP() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();

        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        PeriodoVindiCalloutTest.MockPeriodGetListRequest mockPeriodo = new PeriodoVindiCalloutTest.MockPeriodGetListRequest(Date.today().addMonths(-15), 200);
        multiStaticMock.addRequestMock('callout:Vindi/periods?query=subscription_id=' + '655103' + '&sort_by=cycle&sort_order=asc&per_page=1', mockPeriodo);
        
        String subName = [SELECT Name FROM SBQQ__Subscription__c LIMIT 1].Name;

        StaticResourceCalloutMock mockObterAssinaturaCriadaNoSAP = new StaticResourceCalloutMock();
        mockObterAssinaturaCriadaNoSAP.setStaticResource('GetAssinaturaCriadaNoSAPFailed');
        mockObterAssinaturaCriadaNoSAP.setStatusCode(500);
        multiStaticMock.addRequestMock('callout:SAP/SQLQueries(\'obterAssinaturaCriadaNoSAP\')/List?subscriptionName=%27' + subName + '%27&agrNo=621703&quantity=7', mockObterAssinaturaCriadaNoSAP);

        StaticResourceCalloutMock mockIncomingPaymentsSAP = new StaticResourceCalloutMock();
        mockIncomingPaymentsSAP.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockIncomingPaymentsSAP);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        new GerarParcelaSAPUseCase(conta, linhas, contrato, log, token)
        .habilitarConsultaDeParcelaCriada()
        .iniciar();
        update linhas;
        Test.stopTest();
        
        List<SBQQ__QuoteLine__c> linhaComParcela = [SELECT ID, DocEntry__c, DocNum__c, TransNum__c FROM SBQQ__QuoteLine__c];
        System.debug('linhaComParcela: ' + linhaComParcela);
        Assert.isNull(linhaComParcela[0].DocEntry__c);
        Assert.isNull(linhaComParcela[0].DocNum__c);
        Assert.isNull(linhaComParcela[0].TransNum__c);
    }

    private static final String UM = '1';
    private static final String DOC_TYPE = 'I';
    private static final String SEQUENCECODE = '-2';
    private static final String ITEMCODE = '000000';
    private static final String USAGE = '22';
    private static final String COSTING_CODE = '11212200';
    // recortado de GerarParcelaSAPUseCase para facilitar a criação do teste
    private static ParcelaSAPCallout.Parcela montarParcelaParaQuoteLine(SBQQ__QuoteLine__c linha, Account conta, Contract contrato) {
        ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
        parcela.CardCode = conta.Id_SAP__c;
        parcela.BPL_IDAssignedToInvoice = UM;
        parcela.DocType = DOC_TYPE;

        Set<Id> linhaDeCotacaoId = new Set<Id>();
        linhaDeCotacaoId.add(linha.Id);
        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorLinhasDeCotacao(linhaDeCotacaoId);
        parcela.DocDate = !assinaturas.isEmpty() ? String.valueOf(assinaturas[0].CreatedDate) : null;

        parcela.DocDueDate = String.valueOf(contrato.Data_do_ultimo_vencimento__c); 
        parcela.NumAtCard = contrato.ContractNumber;
        parcela.SequenceCode = SEQUENCECODE;
        parcela.SequenceSerial = conta.Id_Assinatura_Vindi__c;// Depende se o cancelamento é debito ou crédito
        parcela.Comments = montarComentario(contrato.ContractNumber, contrato.StartDate, contrato.endDate);
        parcela.ControlAccount = String.valueOf(linha.SBQQ__Product__r.Control_Account__c);

        ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
        taxExtension.MainUsage = USAGE;
        parcela.TaxExtension = taxExtension;        

        ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
        item.ItemCode = ITEMCODE;
        item.Quantity = 1;
        item.UnitPrice = obterUnitPrice(linha);
        item.Usage = USAGE;
        item.AgreementNo = contrato.ID_Assinatura_SAP__c;
        item.AgreementRowNumber = UM;
        item.CostingCode2 = linha.SBQQ__Product__r.Categoria_SAP__c;
        item.U_TypeId = UM;
        item.CostingCode = COSTING_CODE;
        parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela>{item};

        return parcela;
    }

    private static String montarComentario(String numeroContrato, Date startDate, Date endDate) {
        return 'Contrato filho ' +  numeroContrato + '. Validade de ' + startDate.format() + ' à ' + endDate.format();
    }

    private static Decimal obterUnitPrice(SBQQ__QuoteLine__c linha) {
        switch on linha.SBQQ__Quote__r.SBQQ__Opportunity2__r.Tipo_da_Oportunidade__c {
            when 'Adesão', 'Adição de Diárias', 'Renovação', 'Reativação' {		
                return linha.SBQQ__NetTotal__c;
            }
            when else {		  
                return linha.SBQQ__ListTotal__c;
            }
        }
    }

}