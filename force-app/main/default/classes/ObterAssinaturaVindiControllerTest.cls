@isTest
public class ObterAssinaturaVindiControllerTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @testSetup
    public static void criarDadosTesteConsulta() {
        
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaProductItemAssinaturaVindi';
        request.Endpoint__c = '/subscriptions/{id}/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;


        Account conta = TestUtils.criarConta(true);

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, true);

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, true);

        Id catalogoId = Test.getStandardPricebookId();

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.IdVindi__c = '172758';
        insert produto;

        PricebookEntry pb = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);
        insert pb;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pb , DIARIAS);
        linhaCotacao.IdVindiItemAssinatura__c = '799523';
        linhaCotacao.Ciclos_totais_Legado__c = 12;
        linhaCotacao.Ciclos_passado_Legado__c = 3;
        linhaCotacao.Ciclos_criados_Vindi__c = 1;
        insert linhaCotacao;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contrato = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoId);

        TestUtils.criarAssinatura(true, conta, produto, contrato, linhaCotacao);
    }

    @isTest
    static void deveRetornarInformacoesDeAssinaturasVindiTest() {
        
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProductItemSubscriptionResource');
        multiStaticMock.addRequestMock('callout:Vindi/subscriptions/566857/product_items?per_page=50', mock);

        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetProductItemResource');
        multiStaticMock.addRequestMock('callout:Vindi/product_items', mock2);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        List<ObterAssinaturaVindiController.FlowInputs> flowInputs = new List<ObterAssinaturaVindiController.FlowInputs>();

        ObterAssinaturaVindiController.FlowInputs flowInput = new ObterAssinaturaVindiController.FlowInputs();
        flowInput.assinaturaId = assinatura.id;

        flowInputs.add(flowInput);
        
        Test.startTest();
        List<ObterAssinaturaVindiController.FlowOutputs> outputs = ObterAssinaturaVindiController.executar(flowInputs);
        
        Test.stopTest();
        System.assertEquals(14 , outputs[0].cycles);
        System.assertEquals(4 , outputs[0].uses);
    }

}