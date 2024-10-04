public class ProductRepository extends AbstractRepository {
    public Product2 obterPorProductCode(String productCode){
        return [SELECT 
                Id, 
                IdVindi__c, 
                ProductCode, 
                IdSAP__c,
                Categoria_SAP__c,
                Control_Account__c 
            FROM Product2 
            WHERE ProductCode = :productCode];
    }

    public List<Product2> obterTodosProdutos() {
        return [SELECT 
                Id, 
                Name, 
                ProductCode,
                Valor_Maximo__c,
                Valor_Minimo__c 
            FROM Product2];
    }

    public List<Product2> obterProdutosMontreal() {
        return[SELECT 
                Id, 
                Name, 
                Valor_Minimo__c, 
                Valor_Maximo__c, 
                SBQQ__SortOrder__c, 
                ProductCode
            FROM Product2 
            WHERE Valor_Maximo__c !=null AND IsActive = true 
            ORDER BY SBQQ__SortOrder__c];
    }

    public List<Product2> obterTodosProdutosValidos(){
        return [SELECT 
                Id, 
                Name, 
                ProductCode,
                Valor_Maximo__c,
                Valor_Minimo__c 
            FROM Product2 
            WHERE Valor_Maximo__c != null AND Valor_Minimo__c != null AND IsActive = true
            AND SBQQ__SortOrder__c != null
            ORDER BY SBQQ__SortOrder__c asc];
    }
}