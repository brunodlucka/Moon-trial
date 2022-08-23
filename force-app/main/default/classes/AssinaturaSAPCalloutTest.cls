/**
* @Author: Bruno Pereira
* @Descrição: Classe de Teste.
* @Data: 07/01/2022
*/
@isTest
public class AssinaturaSAPCalloutTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void criarDados(){
		List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'CriarAssinaturaSAP';
        request.Endpoint__c = 'https://hana.clubemontreal.com.br:50000/b1s/v1/BlanketAgreements';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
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
        
        insert requests;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Id bookPadraoId = Test.getStandardPricebookId();
        Contract contrato = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contrato.ID_Assinatura_SAP__c = '620904';
		insert contrato;

        Product2 produto2 = TestUtils.criarProdutoCompletoDuplo();
        produto2.IdSAP__c = '813532';
        insert produto2;

        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto2, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linhaDeCotacao2 = TestUtils.criarLinhaDeCotacao(quote, produto2, entradaTabelaPreco2, 7);
        insert linhaDeCotacao2;
    }

    @isTest
    static void atualizarTest() {
        Log log = new Log();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaSAPResource');
        Test.setMock(HttpCalloutMock.class, mock);

        List<ItensAssinaturaSAPCallout.Value> listaValueobj = new List<ItensAssinaturaSAPCallout.Value>();
        ItensAssinaturaSAPCallout.Value valueobj = new ItensAssinaturaSAPCallout.Value();
        valueobj.ItemCode = '813532';
        valueobj.ItemName = 'Básico Duplo';
        valueobj.Properties1 = 'tYES';
        listaValueobj.add(valueobj);

        ItensAssinaturaSAPCallout.ProductItemsResponse productResponse = new ItensAssinaturaSAPCallout.ProductItemsResponse();
        productResponse.value = listaValueobj;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        List<SBQQ__QuoteLine__c> quoteLines = TestUtils.obterQuoteLinesEncontradas();
       
        AssinaturaSAPCallout.Subscription subscription = new AssinaturaSAPCallout.Subscription().converterItensRecebidosPeloGetDa(quoteLines, conta, productResponse, contrato);
        Test.startTest();
        Integer statusCode = new AssinaturaSAPCallout(log).atualizar(contrato.ID_Assinatura_SAP__c, subscription);
        Test.stopTest();  

        System.assert(log != null);
    }

    @isTest
    static void consultarTest() {
        Log log = new Log();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaSapResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
       
        Test.startTest();
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = new AssinaturaSAPCallout(log).consultar(contrato.ID_Assinatura_SAP__c);
        Test.stopTest();  

        System.assertEquals(620904, subscriptionResponse.AgreementNo);
    }

    @isTest
    static void cadastrarTest_Sucesso() {
        Log log = new Log();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaSAPResource');
        Test.setMock(HttpCalloutMock.class, mock);

        List<ItensAssinaturaSAPCallout.Value> listaValueobj = new List<ItensAssinaturaSAPCallout.Value>();
        ItensAssinaturaSAPCallout.Value valueobj = new ItensAssinaturaSAPCallout.Value();
        valueobj.ItemCode = '813532';
        valueobj.ItemName = 'Básico Duplo';
        valueobj.Properties1 = 'tYES';
        listaValueobj.add(valueobj);

        ItensAssinaturaSAPCallout.ProductItemsResponse productResponse = new ItensAssinaturaSAPCallout.ProductItemsResponse();
        productResponse.value = listaValueobj;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        List<SBQQ__QuoteLine__c> quoteLines = TestUtils.obterQuoteLinesEncontradas();
       
        AssinaturaSAPCallout.Subscription subscription = new AssinaturaSAPCallout.Subscription().converterItensRecebidosPeloGetDa(quoteLines, conta, productResponse, contrato);
        Test.startTest();
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = new AssinaturaSAPCallout(log).cadastrar(subscription);
        Test.stopTest();  

        System.assertEquals('TESTE HELDER PREDIO AO LADO',subscriptionResponse.BPName);
        System.assertEquals('c001', subscriptionResponse.BPCode);
        System.assertEquals(620783, subscriptionResponse.AgreementNo);
    }
    
    @isTest
    static void cadastrarTest_ELSE_Sucesso() {
        Log log = new Log();

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostAssinaturaSAPResource');
        Test.setMock(HttpCalloutMock.class, mock);

        List<ItensAssinaturaSAPCallout.Value> listaValueobj = new List<ItensAssinaturaSAPCallout.Value>();
        ItensAssinaturaSAPCallout.Value valueobj = new ItensAssinaturaSAPCallout.Value();
        valueobj.ItemCode = '00049';
        valueobj.ItemName = 'Básico Duplo';
        valueobj.Properties1 = 'tYES';
        listaValueobj.add(valueobj);

        ItensAssinaturaSAPCallout.ProductItemsResponse productResponse = new ItensAssinaturaSAPCallout.ProductItemsResponse();
        productResponse.value = listaValueobj;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        List<SBQQ__QuoteLine__c> quoteLines = TestUtils.obterQuoteLinesEncontradas();

        Test.startTest();
         AssinaturaSAPCallout.Subscription subscription = new AssinaturaSAPCallout.Subscription().converterItensRecebidosPeloGetDa(quoteLines, conta, productResponse, contrato);
        Test.stopTest();
    }
    
    
}