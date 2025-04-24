@isTest
public class BatchBOsMigracaoReSAPTest {

    @testSetup 
    static void makeData() {

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'ConsultaItensAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        Request_Parameters__c request1 = new Request_Parameters__c();
        request1.name = 'AdicionarDescontoNaAssinaturaVindi';
        request1.Endpoint__c = '/discounts';
        request1.Content_Type__c = 'Application/json';
        request1.Method__c = 'POST';
        request1.TimeOut__c = 20000;
        request1.Named_Credential__c = 'Vindi';
        requests.add(request1);

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.name = 'ObterDescontoVindi';
        request2.Endpoint__c = '/discounts';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'GET';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';
        requests.add(request2);

        insert requests;

        insert FaturaVindiCalloutFixtures.criarParametroDeConsultaDeFatura();

        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '904089';
        insert conta;
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 150);
        insert entradaPadrao;

        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        insert completo;

        PricebookEntry entradaPadrao2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), completo, 300);
        insert entradaPadrao2;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaPadrao, 7);
        linhaBasico.IdVindiItemAssinatura__c = '904089';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        Resgate__c resgateReserva = new Resgate__c();
        insert resgateReserva;

        Resgate__c resgateConversao = new Resgate__c();
        insert resgateConversao;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));

        ativos[0].Resgate__c = resgateReserva.Id;
        ativos[0].Status = 'Reservado';
        ativos[0].Valor_de_resgate__c = 100;

        ativos[1].Resgate__c = resgateConversao.Id;
        ativos[1].Status = 'Em conversão';
        ativos[1].Valor_de_resgate__c = 100;

        insert ativos;
    }

    @isTest
    public static void obterPorAssinaturaTest(){

        MultiHttpCalloutMock multiMock = new MultiHttpCalloutMock();
        //multiMock.addRequestMock('callout:Vindi/product_items/799524', mockProductItem);

        StaticResourceCalloutMock mockBill = new StaticResourceCalloutMock();
        mockBill.setStaticResource('GetBillsResource');
        mockBill.setStatusCode(200);
        multiMock.addRequestMock('callout:Vindi/bills?query=subscription_id:904089&sort_by=created_at&sort_order=desc&per_page=50', mockBill);


        StaticResourceCalloutMock mockDiscount = new StaticResourceCalloutMock();
        mockDiscount.setStaticResource('PostDiscountResource');
        mockDiscount.setStatusCode(200);
        multiMock.addRequestMock('callout:Vindi/discounts/69587', mockDiscount);

        StaticResourceCalloutMock mockDiscount2 = new StaticResourceCalloutMock();
        mockDiscount2.setStaticResource('PostDiscountResource');
        mockDiscount2.setStatusCode(200);
        multiMock.addRequestMock('callout:Vindi/discounts/96676', mockDiscount2);

        StaticResourceCalloutMock mockProduct = new StaticResourceCalloutMock();
        mockProduct.setStaticResource('GetProductItemsResource');
        mockProduct.setStatusCode(200);
        multiMock.addRequestMock('callout:Vindi/product_items/904089/product_items', mockProduct);


        Test.setMock(HttpCalloutMock.class, multiMock);
        
        Test.startTest();

            Database.executeBatch(new BatchBOsMigracaoReSAP(), 1);
        
        Test.stopTest();

    }

    @isTest
    public static List<ManipulacaoMassivaAuxiliarBO__b> obterManipulacaoMassivaAuxiliarBOTeste(){

        Account conta = [SELECT Id FROM Account LIMIT 1];

        List<ManipulacaoMassivaAuxiliarBO__b> auxiliarLista = new List<ManipulacaoMassivaAuxiliarBO__b>(); 

        ManipulacaoMassivaAuxiliarBO__b auxiliar = new ManipulacaoMassivaAuxiliarBO__b();
        auxiliar.Cliente__c = conta.Id;
        auxiliarLista.add(auxiliar);

        return auxiliarLista;
    } 
}