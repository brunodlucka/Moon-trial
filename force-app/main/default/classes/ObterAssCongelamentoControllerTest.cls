@isTest
public class ObterAssCongelamentoControllerTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @testSetup
    public static void criarDadosTesteConsulta() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItemAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;

        Request_Parameters__c requestConsultaAssinatura = new Request_Parameters__c();
        requestConsultaAssinatura.name = 'ConsultaAssinaturaVindi';
        requestConsultaAssinatura.Endpoint__c = '/subscriptions/';
        requestConsultaAssinatura.Content_Type__c = 'Application/json';
        requestConsultaAssinatura.Method__c = 'GET';
        requestConsultaAssinatura.TimeOut__c = 20000;
        requestConsultaAssinatura.Named_Credential__c = 'Vindi';
        insert requestConsultaAssinatura;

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

        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/'+assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c, mock);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);
    }

    @isTest
    static void deveRetornarInformacoesDeAssinaturasVindiTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProductItemResource'); 
        Test.setMock(HttpCalloutMock.class, mock);

        StaticResourceCalloutMock novoMock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetAssinaturaResource');
        Test.setMock(HttpCalloutMock.class, novoMock);
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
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