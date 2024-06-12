/**
 * Classe de repositório de dados do objeto MessagingSession
 * Autor: Leonardo Barão
 * Data: 22/02/2024
 */
public class MessagingSessionRepository extends AbstractRepository {
    public MessagingSession obterSessaoDoMessagingPorId(String sessaoId) {
        return [SELECT Id, Conta__c, IdFila__c, Protocolo__c, Agente__c from MessagingSession WHERE Id =: sessaoId LIMIT 1];
    }
    public List<MessagingSession> obterSessoesDoMessagingComLeadOrigemWhatsApp(List<Id> messagingSessionIds){
        return [SELECT Id, LeadId, Lead.LeadSource, OwnerId, Owner.Name FROM MessagingSession WHERE Id IN :messagingSessionIds AND LeadId <> null AND Lead.LeadSource = 'Whatsapp'];
    }
}