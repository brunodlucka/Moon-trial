@isTest
public class ProdutosMontrealControllerTest {

    @isTest
    public static void obterProdutosPeloPricebookIdTest() {
  
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
 
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        Id pricebookId = Test.getStandardPricebookId();

        PricebookEntry priceBookEntry = TestUtils.criarPricebookEntry(pricebookId, produto, 200.00);
        insert priceBookEntry;

        String catalogoId = priceBookEntry.Pricebook2Id;

        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/Montreal/Produtos/' + catalogoId;

        RestContext.request = request;
        RestContext.response = response;

        List<PricebookEntry> listaProdutos = ProdutosMontrealController.obterProdutosPeloPricebookId();

        System.assert(listaProdutos.size() > 0);
        System.assertEquals(200, listaProdutos[0].UnitPrice);
        System.assertEquals('Básico Duplo', listaProdutos[0].Product2.Name);
    }
}