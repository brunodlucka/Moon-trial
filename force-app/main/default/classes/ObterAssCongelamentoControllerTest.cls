@isTest
public class ObterAssCongelamentoControllerTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @testSetup
    public static void criarDadosTesteConsulta() {
        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();
       
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItemAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        request = new Request_Parameters__c();
        request.name = 'ConsultaAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;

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
        insert linhaCotacao;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contrato = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoId);

        TestUtils.criarAssinatura(true, conta, produto, contrato, linhaCotacao);

        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        
    }

    @isTest
    static void deveRetornarInformacoesDeAssinaturasVindiTest() {
        MultiHttpCalloutMock multiMock = new MultiHttpCalloutMock();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        StaticResourceCalloutMock mockProductItem = new StaticResourceCalloutMock();
        mockProductItem.setStaticResource('GetProductItemResource');
        multiMock.addRequestMock('callout:Vindi/product_items/872082', mockProductItem);

        StaticResourceCalloutMock mockAssinatura = new StaticResourceCalloutMock();
        mockAssinatura.setStaticResource('GetAssinaturaResource');
        multiMock.addRequestMock('callout:Vindi/subscriptions/'+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mockAssinatura);
        
        Test.setMock(HttpCalloutMock.class, multiMock);

        System.debug('assinatura ' + assinatura);
        List<List<String>> ids = new List<List<String>>();
        ids.add(new List<String>{assinatura.Id});
        System.debug('ids ' + ids);
        Test.startTest();
        List<ObterAssinaturasCongelamentoController.OutPut> outputs = ObterAssinaturasCongelamentoController.obterAssinaturasParaCongelamento(ids);
        
        System.debug(outputs);
        Test.stopTest();
        //System.assert(outputs.get(0).informacoesAssinaturas != null , 'Deveria ter retornado uma lisa serializada');
        
        System.Assert(outputs.get(0).informacoesAssinaturas != null, 'Deveria ter retornado as informações');
        System.assertEquals(9, outputs.get(0).parcelasRestantes);
    }
}