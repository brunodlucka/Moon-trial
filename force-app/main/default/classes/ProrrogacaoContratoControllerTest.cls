@isTest
public class ProrrogacaoContratoControllerTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer CICLOS = 3;
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity oportunidade = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, false);
        insert oportunidade;

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, FORMA_DE_PAGAMENTO, true);
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;
        Product2 produtoProrrogacao = TestUtils.criarProdutoTaxaDeProrrogacao();
        insert produtoProrrogacao;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 361.68);
        insert pbe;
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        insert quoteLine;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);

        Date hoje = Date.today();

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produto, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLine.Id;
        assinaturaAtual.SBQQ__SubscriptionStartDate__c = hoje.addMonths(-23);
        assinaturaAtual.SBQQ__SubscriptionEndDate__c = assinaturaAtual.SBQQ__SubscriptionStartDate__c.addMonths(12);
        assinaturaAtual.SBQQ__RenewedDate__c = hoje;
        insert assinaturaAtual;
        
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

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
    static void ProrrogacaoContratoTeste(){
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockLogin = new StaticResourceCalloutMock();
        mockLogin.setStaticResource('LoginSapSucesso');
        multiStaticMock.addRequestMock('https://hana.clubemontreal.com.br:50000/b1s/v1/Login', mockLogin);

        StaticResourceCalloutMock mockParcela = new StaticResourceCalloutMock();
        mockParcela.setStaticResource('PostParcelaSAPResource');
        multiStaticMock.addRequestMock('callout:SAP/Invoices', mockParcela);

        StaticResourceCalloutMock mockProductItemVindi = new StaticResourceCalloutMock();
        mockProductItemVindi.setStaticResource('PostProductItemsResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mockProductItemVindi);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Date hoje = Date.today();

        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        SBQQ__Subscription__c assinaturaAtual = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Account acc = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;
        Asset ativo = TestUtils.criarAtivo(true, acc, produto, assinaturaAtual);

        List<Asset> mudanca = [Select Id, Status From Asset Where Name = 'Diária Completo Duplo'];
        For(Asset item : mudanca){
            item.Status = 'Disponível';
            item.Data_Validade_Inicio__c = hoje.addMonths(-23);
            item.Data_Validade_Fim__c = assinaturaAtual.SBQQ__SubscriptionStartDate__c.addMonths(12);
        }
        update mudanca;

        List<ProrrogacaoContratoController.FlowInputs> listInput = new List<ProrrogacaoContratoController.FlowInputs>();
        ProrrogacaoContratoController.FlowInputs input = new ProrrogacaoContratoController.FlowInputs();
        input.assinaturaIdVindi = 123456;
        input.ciclos = CICLOS;
        input.idAssinatura = assinaturaAtual.Id;
<<<<<<< HEAD
        input.valorMensal = 2000.00;
        input.valorTotal = 6000.00;
=======
        input.valor = 2000.00;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        input.casoId = caso.Id;
        listInput.add(input);

        test.startTest();
        ProrrogacaoContratoController.executar(listInput);
        test.stopTest();

        Asset assetTeste = [Select Id, Name, SBQQ__SubscriptionEndDate__c, Data_Validade_Fim__c From Asset Where SBQQ__CurrentSubscription__c =: assinaturaAtual.Id limit 1];
        System.debug(assetTeste);

        System.assertEquals(assinaturaAtual.SBQQ__SubscriptionEndDate__c.addMonths(CICLOS), assetTeste.Data_Validade_Fim__c);
    }
}