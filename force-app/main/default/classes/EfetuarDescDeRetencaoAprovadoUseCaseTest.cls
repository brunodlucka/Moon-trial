@isTest
public class EfetuarDescDeRetencaoAprovadoUseCaseTest {

    private static final Integer QUANTIDADE_MAXIMA_DE_TRABALHOS_ENFILEIRADOS = 50;

    @TestSetup 
    public static void criarDados(){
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
        assBasico.SBQQ__OriginalQuoteLine__c = linhaBasico.Id;
        insert assBasico;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(false, conta, contato, assunto, assBasico);
        caso.Status = CasePickListsValues.AGUARDANDO_APROVACAO;
        caso.Ciclos_descontados__c = 2;
        caso.Ciclos__c = 12;
        caso.Desconto__c = 15;
        caso.RecordTypeId = CasoTipoDeRegistro.RETENCAO;
        caso.Desconto_aprovado__c = false;
        insert caso;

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
    public static void descontoAprovadoDeveExecutarIntegracoesComVindiESapTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        criarMocks(assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c);

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        inserirTriggerFlow();

        Test.startTest();
        caso.Status = CasePickListsValues.FINALIZADO;
        caso.Desconto_aprovado__c = true;
        update caso;
        Test.stopTest();

        List<Log__c> logs = [SELECT Id, Excecao__c, Endpoint__c, Codigo_Resposta__c FROM Log__c];
        assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        System.assertEquals(3, logs.size(), 'Deveria ter 3 logs');
        for(Log__c log : logs) {
            System.assertEquals('200', log.Codigo_Resposta__c, 'Todos os logs deveriam ter o status code igual a 200');
        }

        System.assertEquals(2.50, assinatura.SBQQ__Discount__c, 'O desconto depois deveria ser de 2.50');
    }

    @isTest
    public static void deveExecutarOperacoesComSucessoQuandoNoMaximo50CasosChegaremNaTriggerTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        criarMocks(assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Administracao_de_Assuntos__c assunto = [SELECT Id, Direito__c FROM Administracao_de_Assuntos__c LIMIT 1];

        List<Case> casosAInserir = new List<Case>();
        for(Integer i=1; i<=QUANTIDADE_MAXIMA_DE_TRABALHOS_ENFILEIRADOS; i++) {
            Case caso = TestUtils.criarCaso(false, conta, contato, assunto, assinatura);
            caso.Status = CasePickListsValues.AGUARDANDO_APROVACAO;
            caso.Ciclos_descontados__c = 2;
            caso.Ciclos__c = 12;
            caso.Desconto__c = 15;
            caso.RecordTypeId = CasoTipoDeRegistro.RETENCAO;
            caso.Desconto_aprovado__c = false;

            casosAInserir.add(caso);
        }
        insert casosAInserir;

       inserirTriggerFlow();

        Test.startTest();
        for(Case caso : casosAInserir) {
            caso.Status = CasePickListsValues.FINALIZADO;
            caso.Desconto_aprovado__c = true;
        }
        update casosAInserir;
        Test.stopTest();

        List<AsyncApexJob> jobs = [SELECT Id, JobType FROM AsyncApexJob WHERE JobType = 'Queueable'];
        List<Log__c> logs = [SELECT Id, Excecao__c, Endpoint__c, Codigo_Resposta__c FROM Log__c];

        System.assertEquals(50, jobs.size(), 'Deveria existir 50 trabalhos do tipo Queueable');
        System.assertEquals(150, logs.size(), 'Deveria ter sido criado 150 logs');
    }

    private static void criarMocks(String idAssinaturaVindi) {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        System.assertEquals(null, assinatura.SBQQ__Discount__c, 'Não deveria ter desconto antes');

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostDiscountResource');
        multiStaticMock.addRequestMock('callout:Vindi/discounts', mock);

        StaticResourceCalloutMock mock1 = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+idAssinaturaVindi, mock1);

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostDescontoRetencaoSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/IncomingPayments', mockParcela);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }

    private static void inserirTriggerFlow() {
        TriggerFlow__c tf = new TriggerFlow__c();
        tf.Caso_Trigger__c = true;
        insert tf;
    }
}
