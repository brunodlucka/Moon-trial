/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto PricebookEntry
 * @Data: 27/10/2021
 */

public class PricebookEntryRepository extends AbstractRepository {

    public PricebookEntry obterPor(Id pricebookEntryId){
        List<PricebookEntry> result = [SELECT 
                                        Id, 
                                        UnitPrice,
                                        Pricebook2Id,
                                        Product2Id
                                        FROM PricebookEntry
                                        WHERE id =:pricebookEntryId];
        if (result.size() > 0) {
            return result[0];
        }

        return null;
    }

    public List<PricebookEntry> obterProdutosSite(){
        return [SELECT Id,
                       Product2.Name,
                       UnitPrice,
                       Preco_de_Lista_Mensal__c, 
                       Pricebook2.IsStandard,
                       Product2.Id, 
                       Pricebook2Id, 
                       Product2.ProductCode,
                       Product2.Valor_Maximo__c,
                       Product2.Valor_Minimo__c,
                       Product2.VendaOnline__c,
                       Product2.Family
                FROM PricebookEntry
                WHERE IsActive = true 
                  AND Product2.SBQQ__SortOrder__c != null
                  AND Product2.Valor_Maximo__c != null 
                  AND Product2.Valor_Minimo__c != null 
                  AND Product2.IsActive = true
                  AND Pricebook2.IsStandard = true
                  ORDER BY Product2.SBQQ__SortOrder__c ASC];
    }

    public List<PricebookEntry> obterProdutosParaMontreal(Id pricebookId) {
        return [SELECT 
                    Id,
                    Product2.Name,
                    UnitPrice,
                    Preco_de_Lista_Mensal__c
                FROM PricebookEntry
                WHERE IsActive = true 
                AND Pricebook2Id =: pricebookId
                AND Product2.SBQQ__SortOrder__c != null];
    }

    public PricebookEntry obterPor(Id pricebookId, String productCode) {
        List<PricebookEntry> produtos = [SELECT 
                                            Id,
                                            Product2.IdVindi__c,
                                            Product2Id,
                                            UnitPrice
                                        FROM PricebookEntry
                                        WHERE IsActive = true 
                                        AND Pricebook2Id =: pricebookId
                                        AND ProductCode =: productCode];

        if(produtos.size() > 0)
            return produtos.get(0);
        return null;
    }
    
    public PricebookEntry obterPorPriceBookIdAndProduct2Id(Id pricebookId, String product2Id ) {
        List<PricebookEntry> produtos = [SELECT 
                                            Id,
                                            Product2.IdVindi__c,
                                            UnitPrice
                                        FROM PricebookEntry
                                        WHERE IsActive = true 
                                        AND Pricebook2Id =: pricebookId
                                        AND Product2Id  =: product2Id];

        if(produtos.size() > 0)
            return produtos.get(0);
        return null;
    }

    public PricebookEntry obterPorProdutoNoCatalogoStandard(Id produtoId) {
        List<PricebookEntry> produtos = [SELECT 
                                            Id,
                                            Pricebook2Id,
                                            Product2.IdVindi__c,
                                            Product2Id,
                                            UnitPrice
                                        FROM PricebookEntry
                                        WHERE IsActive = true 
                                        AND Pricebook2.IsStandard = true
                                        AND Product2Id =: produtoId];

        if(produtos.size() > 0)
            return produtos.get(0);
        return null;
    }
}