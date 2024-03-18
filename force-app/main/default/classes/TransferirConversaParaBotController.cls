/**
 * Controller chamada pelo LWC conversationCustom para realizar transferência da conversa do agente para a Mel (BOT).
 * Autor: Leonardo Barão
 * Data: 08/03/2024
 */
public without sharing class TransferirConversaParaBotController {

    @AuraEnabled
    public static Boolean realizarTransferenciaConversa(String conversationId, String contaId) {
        Boolean transferenciaConcluida = false; 
      
        TransferirConversaParaBotUseCase useCase = new TransferirConversaParaBotUseCase(conversationId, contaId);
        transferenciaConcluida = useCase.executarTransferencia();

        return transferenciaConcluida;
    }
}