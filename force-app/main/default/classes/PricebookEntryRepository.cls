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

    public List<PricebookEntry> obterProdutosParaMontreal(Id pricebookId) {
        return [SELECT 
                    Id,
                    Product2.Name,
                    UnitPrice,
                    Preco_de_Lista_Mensal__c
                FROM PricebookEntry
                WHERE IsActive = true 
                AND Pricebook2Id =: pricebookId
                AND ProductCode !=: ConfiguracaoEmpresaUtils.PRODUTO_TAXA_VERIFICACAO];
    }

    public PricebookEntry obterPor(Id pricebookId, String productCode) {
        List<PricebookEntry> produtos = [SELECT 
                                            Id,
                                            Product2.IdVindi__c,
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
}