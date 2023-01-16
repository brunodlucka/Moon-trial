@isTest 
public class GerarParcelaMultaSAPUseCaseTest {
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

        insert requests;
    }
    
    @isTest
    static void criarParcelaMultaTest() {
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        assinatura.DiariasUtilizadas__c = 1;
        update assinatura;
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto, assinatura);
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        GerarParcelaMultaSAPUseCase.ParametrosEntrada parametros = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        parametros.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        parametros.categoriaSAP = '32156';
        parametros.conta = TestUtils.obterPrimeiraContaEncontrada();
        parametros.contrato = TestUtils.obterPrimeiroContratoEncontrado();
        parametros.controlAccount = '65566';
        parametros.linha = [SELECT ID,
                                    SBQQ__ProductCode__c,
                                    DocNum__c,
                                    TransNum__c
                            FROM SBQQ__QuoteLine__c
                            WHERE SBQQ__ProductCode__c =: ConfiguracaoEmpresaUtils.PRODUTO_MULTA LIMIT 1];
        parametros.log = log;
        parametros.token = token;
        parametros.totalMultas =300.00;
            
        Test.startTest();
        new GerarParcelaMultaSAPUseCase(parametros).iniciar();
        update linhas;
        Test.stopTest(); 
        
        SBQQ__QuoteLine__c linhaMulta = [SELECT ID, DocEntry__c,SBQQ__ProductCode__c FROM SBQQ__QuoteLine__c WHERE SBQQ__ProductCode__c =: 'MULTA'];
        System.debug(linhaMulta);    
    }
    
    @isTest
    static void catch_Test(){
        Log log = new Log();
        TokenSAP token = new TokenSAP(log);
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Id_Assinatura_Vindi__c = '655103';
        update conta;
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        List<SBQQ__QuoteLine__c> linhas =  TestUtils.obterQuoteLinesEncontradas();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        contrato.ID_Assinatura_SAP__c = '621703';
        contrato.Data_do_ultimo_vencimento__c = Date.today();
        update contrato;
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        assinatura.DiariasUtilizadas__c = 1;
        update assinatura;
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto, assinatura);
        
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        GerarParcelaMultaSAPUseCase.ParametrosEntrada parametros = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        parametros.assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        parametros.log = log;
        parametros.token = token;
        parametros.totalMultas =300.00;
            
        Test.startTest();
        new GerarParcelaMultaSAPUseCase(parametros).iniciar();
        update linhas;
        Test.stopTest();
        
        Log__c logs = [SELECT ID, Tipo__c FROM Log__c WHERE Tipo__c = 'Exceção' LIMIT 1];
        System.assert(logs != null);
    }
}