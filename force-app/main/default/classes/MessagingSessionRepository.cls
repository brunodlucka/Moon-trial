/**
 * Classe de repositório de dados do objeto MessagingSession
 * Autor: Leonardo Barão
 * Data: 22/02/2024
 */
public class MessagingSessionRepository extends AbstractRepository {
    public MessagingSession obterSessaoDoMessagingPorId(String sessaoId) {
        return [SELECT Id, Conta__c, IdFila__c, Protocolo__c, Agente__c from MessagingSession WHERE Id =: sessaoId LIMIT 1];
    }
}