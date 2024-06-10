/**
 * UseCase utilizada para realizar a transferência da conversa do agente para a Mel (BOT).
 * Finalidade de realizar a transferência para a Mel enviar a pesquisa NPS no final do atendimento. 
 * Autor: Leonardo Barão
 * Data: 08/03/2024
 */
public class TransferirConversaParaBotUseCase {
    String messagingSessionId;
    String tokenAgente;
    String conversationId;
    String contaId;
    Log log;

    AgenteOmniCallout agenteOmniCallout;
    AgenteOmniCallout.TransferenciaFactory factoryRequest;

    /* API Name do flow utilizado para rotear Sessão do Messaging para o BOT */
    private static final String API_NAME_FLOW = 'OmniFlowInboundRotearParaMelNPS';

    public TransferirConversaParaBotUseCase(String messagingSessionId, String conversationId, String contaId) {
        this.messagingSessionId = messagingSessionId;
        this.conversationId = conversationId;
        this.contaId = contaId;
        this.log = new Log();
        this.agenteOmniCallout = new AgenteOmniCallout(log);
        this.factoryRequest = new AgenteOmniCallout.TransferenciaFactory();
    }

    public Boolean executarTransferencia() {
        Boolean transferenciaConcluida;

        try {
            obterTokenAgente();
            transferenciaConcluida = transferirConversaDoAgenteParaOBot();
            if (transferenciaConcluida) {
                removerAgenteDaConversa();
            }

            atualizarAgenteNaSessaoDoMessaging();
        } catch (Exception ex) {
            transferenciaConcluida = false;
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.contaId);
            this.log.salvar();
        }

        return transferenciaConcluida;
    }

    private void obterTokenAgente() {
        this.tokenAgente = this.agenteOmniCallout.autenticar(this.factoryRequest.montarObjetoAutenticarRequest(UserInfo.getSessionId()));
    }

    private Boolean transferirConversaDoAgenteParaOBot() {
        String flowId = [SELECT DurableId FROM FlowDefinitionView WHERE ApiName =: API_NAME_FLOW LIMIT 1].DurableId;
        return this.agenteOmniCallout.transferirConversa(this.factoryRequest.montarObjetoTransferirConversaRequest(this.conversationId, flowId), this.tokenAgente);
    }

    private Boolean removerAgenteDaConversa() {
        return this.agenteOmniCallout.removerParticipanteConversa(this.factoryRequest.montarObjetoRemoverParticipanteConversaRequest(this.conversationId, UserInfo.getUserId().substring(0, 15)), this.tokenAgente);
    }

    private void atualizarAgenteNaSessaoDoMessaging() {
        MessagingSession msgSession = new MessagingSession(Id = this.messagingSessionId, Agente__c = UserInfo.getUserId());
        update msgSession;
    }
}