public class ResgateDeCreditoRepository extends AbstractRepository {

    public List<Resgate_de_Credito__c> obterPorResgates(List<String> resgatesIds) {
        return [SELECT Id
            		FROM Resgate_de_Credito__c
                	WHERE Resgate__c IN: resgatesIds];
    }
}