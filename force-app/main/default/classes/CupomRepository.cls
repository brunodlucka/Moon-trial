public class CupomRepository extends AbstractRepository {
    
    public Cupom__c obterCupomPorId(Id cupomId) {
        return [SELECT Id, Name, Qntde_desconto__c, Validade__c,ProdutosPermitidos__c FROM Cupom__c WHERE Id =: cupomId LIMIT 1];
    }

    public static List<Cupom__c> obterCupomPorNome(String nome){
        return [SELECT Id, Name, Qntde_desconto__c, Validade__c, Ativo__c,ProdutosPermitidos__c,QuantidadeMinimaDeDiarias__c FROM Cupom__c WHERE Name =: nome LIMIT 1];
    }
}