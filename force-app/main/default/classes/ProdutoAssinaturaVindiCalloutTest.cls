/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe de Teste da ProdutoAssinaturaVindiCallout
 * @Data: 22/12/2021
 */

@isTest
public class ProdutoAssinaturaVindiCalloutTest {
 
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
	public static final Integer DIARIAS = 7;

    @testSetup
    public static void criarDadosTesteConsulta() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.name = 'AtualizarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'PUT';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.name = 'AdicionarProdutoNaAssinaturaVindi';
        request2.Endpoint__c = '/product_items';
        request2.Content_Type__c = 'Application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'Vindi';

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.name = 'ConsultaItemAssinaturaVindi';
        request3.Endpoint__c = '/product_items';
        request3.Content_Type__c = 'Application/json';
        request3.Method__c = 'GET';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'Vindi';

        Request_Parameters__c request4 = new Request_Parameters__c();
        request4.name = 'DeletarProdutosNaAssinaturaVindi';
        request4.Endpoint__c = '/product_items';
        request4.Content_Type__c = 'Application/json';
        request4.Method__c = 'DELETE';
        request4.TimeOut__c = 20000;
        request4.Named_Credential__c = 'Vindi';

        Request_Parameters__c request5 = new Request_Parameters__c();
        request5.name = 'ConsultaItensAssinaturaVindi';
        request5.Endpoint__c = '/product_items';
        request5.Content_Type__c = 'Application/json';
        request5.Method__c = 'GET';
        request5.TimeOut__c = 20000;
        request5.Named_Credential__c = 'Vindi';

        insert new List<Request_Parameters__c> {request, request2, request3, request4, request5};
        
        Account conta = TestUtils.criarConta(true);
        
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, true);
        opt.SBQQ__PrimaryQuote__c = cotacao.Id;
        opt.Type = AccountPickListsValues.PROSPECT;
        opt.Bypass_Validacao__c = true;
        opt.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        update opt;
        
        Id catalogoId = Test.getStandardPricebookId();
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
        
        PricebookEntry pb = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);
        insert pb;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pb , DIARIAS);
        insert linhaCotacao;
    }

    @isTest
    public static void obterPorItemDaAssinaturaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProductItemResource'); 
        Test.setMock(HttpCalloutMock.class, mock);

        ProdutoAssinaturaVindiCallout produtoCallout = new ProdutoAssinaturaVindiCallout();

        Test.startTest();
        ProdutoAssinaturaVindiCallout.ProductItemResponse itemResponse = produtoCallout.obterPorItemDaAssinatura('872082');
        Test.stopTest();

        System.assertEquals(true, itemResponse.integrouComSucesso());
        System.assert(itemResponse.obterItemDoProduto() != null);
        System.assertEquals('872082', itemResponse.product_item.id);
        System.assertEquals('active', itemResponse.product_item.status);
        System.assertEquals(12, itemResponse.product_item.cycles);
        System.assertEquals(7, itemResponse.product_item.quantity);
        System.assertEquals(3, itemResponse.product_item.uses);
        System.assertEquals(15.45, itemResponse.obterItemDoProduto().discounts[0].obterValor());
        System.assertEquals(139.04, itemResponse.obterItemDoProduto().obterValorDaParcela());
    }
    
    @isTest
    public static void atualizarQuantidadeProdutoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PutProductItemsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.status = 'active';
        productItem.quantity = 8;
        productItem.id = '813381';

        Test.startTest();
        Log log = new Log();
        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(log);
        ProdutoAssinaturaVindiCallout.ProductItemResponse itemResponse = produtoAssinaturaVindiCallout.atualizarQuantidadeProduto(productItem);
        produtoAssinaturaVindiCallOut.salvarLogs(conta.Id);
        Test.stopTest();

        System.assertEquals('813381', itemResponse.product_item.id);
        System.assertEquals('active', itemResponse.product_item.status);
        System.assertEquals(12, itemResponse.product_item.cycles);
        System.assertEquals(8, itemResponse.product_item.quantity);
    }

    @isTest
    public static void adicionarProdutoNaAssinaturaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostProductItemsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        productItem.status = 'active';
        productItem.quantity = 2;
        pricingSchema.schema_type = 'per_unit';
        pricingSchema.price = 66.21;
        productItem.pricing_schema = pricingSchema;
        productItem.subscription_id = 585009;
        productItem.product_id = 160010;
        productItem.cycles = 8;

        Test.startTest();
        Log log = new Log();
        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(log);
        ProdutoAssinaturaVindiCallout.ProductItemResponse itemResponse = produtoAssinaturaVindiCallout.adicionarProdutoNaAssinatura(productItem);
        produtoAssinaturaVindiCallOut.salvarLogs(conta.Id);
        Test.stopTest();

        System.assertEquals('813532', itemResponse.product_item.id);
        System.assertEquals('active', itemResponse.product_item.status);
        System.assertEquals(8, itemResponse.product_item.cycles);
        System.assertEquals(2, itemResponse.product_item.quantity);
    }
    
    @isTest
    public static void deletarProdutosNaAssinaturaTest(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('DeleteProdutoAssinaturaVindiResource');
        Test.setMock(HttpCalloutMock.class, mock);

        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();

        ProdutoAssinaturaVindiCallout deleteProdutoCallout = new ProdutoAssinaturaVindiCallout();
        
        Test.startTest();
        ProdutoAssinaturaVindiCallout.ProductItemResponse itemResponse = deleteProdutoCallout.deletarProdutosNaAssinatura('844033');
        deleteProdutoCallout.salvarLogs(cotacao);
        Test.stopTest();

        System.assertEquals('844033', itemResponse.obterItemDoProduto().id);
        System.assertEquals('deleted', itemResponse.obterItemDoProduto().status);
        System.assertEquals(12, itemResponse.obterItemDoProduto().cycles);
        System.assertEquals(7, itemResponse.obterItemDoProduto().quantity);
        System.assertEquals(0, itemResponse.obterItemDoProduto().obterUsos());
        System.assertEquals(12, itemResponse.obterItemDoProduto().obterQuantidadeDeParcelasRestantes());
        System.assertEquals(true, itemResponse.integrouComSucesso());
        System.assertEquals(12, itemResponse.obterItemDoProduto().obterCiclos());
    }

    @isTest
    public static void obterPorAssinaturaTest(){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GetProductItemsResource');
        Test.setMock(HttpCalloutMock.class, mock);

        ProdutoAssinaturaVindiCallout obterPorAssinaturaCallout = new ProdutoAssinaturaVindiCallout();
        
        Test.startTest();
        ProdutoAssinaturaVindiCallout.ProductItemsResponse itemResponse = obterPorAssinaturaCallout.obterPorAssinatura('656018');
        Test.stopTest();

        System.assertEquals('904089', itemResponse.obterItensDeProduto()[0].id);
        System.assertEquals('active', itemResponse.obterItensDeProduto()[0].status);
        System.assertEquals(2, itemResponse.obterItensDeProduto()[0].obterUsos());
        System.assertEquals(12, itemResponse.obterItensDeProduto()[0].cycles);
        System.assertEquals(3, itemResponse.obterItensDeProduto()[0].quantity);
    }

    @isTest
    static void converterDaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        SBQQ__QuoteLine__c line = TestUtils.obterPrimeiraQuoteLineEncontrada();
        
        Test.startTest();
        ProdutoAssinaturaVindiCallout.ProductItem ProductItem = new ProdutoAssinaturaVindiCallout.ProductItem().converterDa(line, conta.Id_Assinatura_Vindi__c );
        Test.stopTest();
        
        System.assert(ProductItem != null);
    }
}