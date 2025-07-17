public class ProtocoloRepository extends AbstractRepository {

    public Protocolo__c obterPorId (Id protocoloId) {
        List<Protocolo__c> protocolos = [SELECT Id,
                                                Name
                                            FROM Protocolo__c
                                            WHERE Id =: protocoloId];

        if (protocolos.size() > 0) {
            return protocolos[0];
        }

        return null;
    }

    public List<Protocolo__c> obterComContaPelosIds (List<Id> ids) {
        return [SELECT Id, 
                        Name,
                        CreatedDate,
                        Conta__r.Name, Conta__r.Email__c
                    FROM Protocolo__c
                    WHERE Id IN :ids];
    }

    public Protocolo__c obterUltimoProtocoloCriadoDa(Account conta) {
        List<Protocolo__c> protocolos = [SELECT Id,
                                                Name,
                                                Conta__c,
                                                Contato__c
                                            FROM Protocolo__c
                                            WHERE Conta__c =: conta.Id
                                            ORDER BY CreatedDate
                                            DESC
                                            LIMIT 1];

        if (protocolos.size() > 0) {
            return protocolos[0];
        }

        return null;
    }
}