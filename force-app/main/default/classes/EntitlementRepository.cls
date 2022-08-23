public class EntitlementRepository extends AbstractRepository {

    public Entitlement obterPor(String nome) {
        List<Entitlement> direitos = [SELECT Id,
                                            AccountId,
                                            Name,
                                            Status,
                                            Type,
                                            StartDate
        FROM Entitlement 
        WHERE Name =: nome];

        if (direitos.size() > 0) {
            return direitos[0];
        }
        return null;
    }
}