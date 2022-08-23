public class ProductRepository extends AbstractRepository {
    public Product2 obterPorProductCode(String productCode){
        return [SELECT Id, IdVindi__c, ProductCode, IdSAP__c,Categoria_SAP__c,Control_Account__c FROM Product2 WHERE ProductCode = :productCode];
    }

    public List<Product2> obterTodosProdutos() {
        return [SELECT Id, Name, ProductCode,Valor_Maximo__c,Valor_Minimo__c FROM Product2];
    }
}