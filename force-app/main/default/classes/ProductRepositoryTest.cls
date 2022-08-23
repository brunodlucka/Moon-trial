@isTest
public class ProductRepositoryTest {
    @TestSetup
    static void makeData(){
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;
    }

    @isTest 
    static void obterPorProductCodeTest() {
        Product2 produtoResposta = new ProductRepository().obterPorProductCode('BASICODUPLO');
        System.assert(produtoResposta != null);
    }
    
    @isTest
    static void obterTodosProdutosTest() {
        List<Product2> produtos = new ProductRepository().obterTodosProdutos();
        System.assert(produtos.size() != 0);        
    }
}