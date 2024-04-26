/**
 * Controller chamada pelo LWC conversationCustom para realizar transferência da conversa do agente para a Mel (BOT).
 * Autor: Leonardo Barão
 * Data: 08/03/2024
 */
global without sharing class TransferirConversaParaBotController {

    @AuraEnabled
    global static Boolean realizarTransferenciaConversa(String messagingSessionId, String conversationId, String contaId) {
        Boolean transferenciaConcluida = false; 
      
        TransferirConversaParaBotUseCase useCase = new TransferirConversaParaBotUseCase(messagingSessionId, conversationId, contaId);
        transferenciaConcluida = useCase.executarTransferencia();

        return transferenciaConcluida;
    }
}