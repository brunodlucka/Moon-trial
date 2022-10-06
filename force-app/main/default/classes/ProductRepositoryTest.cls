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
        System.assert(produtoResposta != null, 'TESTE');
    }
    
    @isTest
    static void obterTodosProdutosTest() {
        List<Product2> produtos = new ProductRepository().obterTodosProdutos();
        System.assert(produtos.size() != 0, 'TESTE');
    }

    @isTest
    static void obterProdutosMontrealTest(){
        List<Product2> produtos = new ProductRepository().obterProdutosMontreal();
        System.assert(produtos != null, 'TESTE');
    }

    @isTest
    static void obterTodosProdutosValidosTest() {
        List<Product2> produtos = new ProductRepository().obterTodosProdutosValidos();
        System.assert(produtos != null, 'TESTE');
    }    
}