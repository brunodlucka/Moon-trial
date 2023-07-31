public class CupomRepository extends AbstractRepository {
    
    public Cupom__c obterCupomPorId(Id cupomId) {
        return [SELECT Id, Name, Qntde_desconto__c, Validade__c FROM Cupom__c WHERE Id =: cupomId LIMIT 1];
    }
}