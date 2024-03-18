/**
 * Controller utilizada para vincular a fila de roteamento do Bot ao objeto MessagingSession.
 * Finalidade: Utilizar o Id da Fila para realizar roteamento dinâmico pelo Omni-Flow na transferência para o agente.
 * Autor: Leonardo Barão
 * Data: 22/02/2024
 */
global class VincularFilaPeloBotController {

    @InvocableMethod (label = 'Vincular fila de roteamento na Sessão de Messaging pelo Bot')
    global static void executar(List<BotInputs> inputs) {
        BotInputs botInput = inputs.get(0);
        MessagingSessionRepository sessaoMsgRepo = new MessagingSessionRepository();
        MessagingSession sessaoMsg = sessaoMsgRepo.obterSessaoDoMessagingPorId(botInput.messagingSessionId);

        try {
            QueueSobject fila = new FilaRepository().obterFilaMessagingSession(botInput.nomeFila);
            sessaoMsg.IdFila__c = fila?.QueueId;
            sessaoMsgRepo.atualizar(sessaoMsg);
        } catch (Exception ex) {
            Log log = new Log();
            log.excecaoSemSalvar(ex);
            log.setContaId(sessaoMsg?.Conta__c);
            log.salvar();
        }
    }

    global class BotInputs {
        @InvocableVariable
        public String nomeFila;

        @InvocableVariable
        public Id messagingSessionId;
    }
}