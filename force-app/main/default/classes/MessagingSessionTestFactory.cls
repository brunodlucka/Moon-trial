/**
 * Classe que cria um registro de Sessão do Messaging para ser utilizado pelas classes de teste. 
 * Autor: Leonardo Barão
 * Data: 19/03/2024
 */
@isTest
public without sharing class MessagingSessionTestFactory {

    public static MessagingSession criarRegistroDeMessagingSession() {
        /** Cria registro no objeto Conversation usando CSV */
        List<SObject> listSObject = Test.loadData(Conversation.getSObjectType(), 'CSVMessagingSessionConversationMock');
        Conversation conversation = (Conversation) listSObject[0];
        
        /** Recupera um canal de mensagem previamente inserido na ORG */
        MessagingChannel mc = [SELECT Id, DeveloperName FROM MessagingChannel WHERE DeveloperName = 'Web_Chat' LIMIT 1];
    
        /** Cria usuário final para vincular na Sessão do Messaging */
        MessagingEndUser endUser = new MessagingEndUser();
        endUser.Name = 'Fake';
        endUser.MessageType = 'EmbeddedMessaging';
        endUser.MessagingPlatformKey = 'FakeKey';
        endUser.MessagingChannelId = mc.Id;
        insert endUser;

        /** Cria registro de Sessão do Messaging */
        MessagingSession ms = new MessagingSession();
        ms.MessagingChannelId = mc.Id;
        ms.MessagingEndUserId = endUser.Id;
        ms.Status = 'Active';
        ms.ConversationId = conversation.Id;
        insert ms;

        return ms;
    }
}