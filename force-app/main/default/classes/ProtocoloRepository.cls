/**
 * @Author: Gabriel Oliveira
 * @Descrição: Repositorio do objeto Protocolo
 * @Data: 10/11/2021
 */

public class ProtocoloRepository extends AbstractRepository {

    public Protocolo__c obterPorId(Id protocoloId) {
        List<Protocolo__c> protocolos = [SELECT Id,
                                                Name
        FROM Protocolo__c
        WHERE Id =: protocoloId];

        if (protocolos.size() > 0) {
            return protocolos[0];
        }
        return null;
    }
}