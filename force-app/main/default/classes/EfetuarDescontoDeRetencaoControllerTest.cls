@isTest
public class EfetuarDescontoDeRetencaoControllerTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @TestSetup 
    static void setup(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        insert basico;
        
        Product2 multa = TestUtils.criarProdutoMulta();

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        				   	linhaBasico.SBQQ__Renewal__c = false;
        				   	linhaBasico.SBQQ__Existing__c = false;
        					linhaBasico.IdVindiItemAssinatura__c ='872082';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico};
        insert assinaturas;
        
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto, assBasico);
        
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
        request.Endpoint__c = '/IncomingPayments	';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'SAP';
        request.Content_Type__c = 'application/json';
        requests.add(request);
        
        request = new Request_Parameters__c();
        request.name = 'AdicionarDescontoNaAssinaturaVindi';
        request.Endpoint__c = '/discounts';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    static void deveRetornarInformacoesDeAssinaturasVindiTest() {
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock);
        
		StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock1);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        
        System.debug('assinatura ' + assinatura);
        List<EfetuarDescontoDeRetencaoController.FlowInput> flowInputs = new List<EfetuarDescontoDeRetencaoController.FlowInput>();

        EfetuarDescontoDeRetencaoController.FlowInput flowInput = new EfetuarDescontoDeRetencaoController.FlowInput();
        flowInput.IdAssinatura = assinatura.id;
        flowInput.idCaso = caso.id;
        flowInput.descontoAplicado = 8.00;
        flowInput.ciclosdDescontados = 3.00;
        flowInput.cycles = 12;

        flowInputs.add(flowInput);
        
        Test.startTest();
        EfetuarDescontoDeRetencaoController.efetuar(flowInputs);      
        Test.stopTest();
        
        Case casoAtualizado = [SELECT Id, Status, Desconto__c, Ciclos_descontados__c, RecordTypeId FROM Case];
        System.debug('casoAtualizado ' + casoAtualizado);
        System.assertEquals( 'Finalizado' , casoAtualizado.Status);
        System.assertEquals( 8.00 , casoAtualizado.Desconto__c);
    	System.assertEquals( 3 , casoAtualizado.Ciclos_descontados__c);
    }
}