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

        Request_Parameters__c request6 = new Request_Parameters__c();
        request6.name = 'MigraçãoRESAP';
        request6.Endpoint__c = '/subscriptions/data';
        request6.Method__c = 'GET';
        request6.TimeOut__c = 20000;
        request6.Named_Credential__c = 'Migracao_RESAP';

        insert new List<Request_Parameters__c> {request, request2, request3, request4, request5, request6};
        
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

    @isTest
    static void MigracaoResponseTest() {

        Test.setMock(HttpCalloutMock.class, new MockResponseMigracaoRESAP());

        ProdutoAssinaturaVindiCallout obterPorAssinaturaMigracaoCallout = new ProdutoAssinaturaVindiCallout();
        
        Test.startTest();
        ProdutoAssinaturaVindiCallout.MigracaoResponse migracaoResponse = obterPorAssinaturaMigracaoCallout.obterPorAssinaturaMigracao('904089');     
        Test.stopTest();

        System.assertEquals('904089', migracaoResponse.results[0].subscription_id);

    }

    public class MockResponseMigracaoRESAP implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            String responseBody = '{"results":[{"discounts":[],"bills":[{"id":6061715,"code":null,"amount":"296.45","installments":1,"status":"pending","seen_at":null,"billing_at":null,"due_at":"2021-11-24T23:59:59.000-03:00","payment_method_code":"bank_debit","url":"https://sandbox-app.vindi.com.br/customer/bills/6061715?token=b9f03b3e-f3a3-4930-91da-a0509c17bb4f","created_at":"2021-11-24T11:34:12.000-03:00","updated_at":"2021-11-24T11:34:12.000-03:00","bill_items":[{"id":12426045,"amount":"296.45","quantity":7,"pricing_schema":{"price":"42.35","schema_type":"per_unit"},"product":{"id":172750,"name":"Ideal Duplo","code":null},"product_item":{"id":904089,"product":{"id":172760,"name":"Black Triplo","code":null}},"discount":{"id":69588,"discount_type":"amount","percentage":null,"amount":"600.0","quantity":null,"cycles":1}}],"charges":[{"id":"6156432","status":"paid","due_at":"2021-11-24T23:59:59.000-03:00","paid_at":"2021-11-25T23:59:59.000-03:00","print_url":null,"payment_method_code":"bank_debit","payment_method":{"id":6556,"public_name":"Dï¿½bito em conta","name":"Dï¿½bito em Conta (Todos os Bancos)","code":"bank_debit","type":"PaymentMethod::BankDebit"}},{"id":"6156433","status":"pending","due_at":"2021-11-24T23:59:59.000-03:00","paid_at":"2021-11-25T23:59:59.000-03:00","print_url":"https://sandbox-app.vindi.com.br/customer/charges/5924665?b=6065734&m=6236&t=5b7fda48-1e7c-44a2-a658-ae9c2d3f6059","payment_method":{"id":6556,"public_name":"Dï¿½bito em conta","name":"Dï¿½bito em Conta (Todos os Bancos)","code":"bank_debit","type":"PaymentMethod::BankDebit"}}],"customer":{"id":1270757,"name":"Teste Cotacao 6","email":"teste@cotacao6.com","code":null},"period":{"id":6025798,"billing_at":"2021-11-24T00:00:00.000-03:00","cycle":1,"start_at":"2021-12-10T00:00:00.000-03:00","end_at":"2022-01-09T23:59:59.000-03:00","duration":2678399},"subscription":{"id":566857,"code":null,"plan":{"id":63984,"name":"Montreal Viagens","code":null},"customer":{"id":1270757,"name":"Teste Cotacao 6","email":"teste@cotacao6.com","code":null}}}],"product_items":[{"id":904089,"status":"active","uses":2,"cycles":12,"quantity":3,"created_at":"2022-05-18T11:17:21.000-03:00","updated_at":"2022-06-20T10:33:44.000-03:00","product":{"id":172760,"name":"Black Triplo","code":null},"pricing_schema":{"id":584194,"short_format":"R$ 136,23 / unidade","price":"136.23","minimum_price":null,"schema_type":"per_unit","pricing_ranges":[],"created_at":"2022-05-18T11:17:21.000-03:00"},"discounts":[{"id":69587,"discount_type":"amount","percentage":null,"amount":"600.0","quantity":null,"cycles":1}]}],"subscription_id":"904089"}]}';
            res.setBody(responseBody);
            res.setStatusCode(200);
            return res;
        }
    }
}