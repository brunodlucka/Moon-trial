public class AgentWorkTriggerHandler {

    public List<AgentWork> newRecordList;
    public Map<Id, AgentWork> oldRecordMap;
    
    public List<Id> workItemIds;
    public List<MessagingSession> sessoesDoMessagingOrigemWhatsApp;
    public MessagingSessionRepository messagingSessionRepo;
    public AtribuirLeadNaSessaoDoMsgUseCase atribuirLead;
    public String idFila;

    public void iniciar(){
        try {

            System.debug('AgentWorkTriggerHandler - Iniciar');

            this.messagingSessionRepo = new MessagingSessionRepository();
            this.sessoesDoMessagingOrigemWhatsApp = new List<MessagingSession>();
            this.workItemIds = new List<Id>();
            this.atribuirLead = new AtribuirLeadNaSessaoDoMsgUseCase();
            this.idFila = obterIdFila();

            for(AgentWork work : newRecordList){

                if(chatVendasAceitoPorAgente(work)){
                    this.workItemIds.add(work.WorkItemId);
                }
            }

            if(workItemIds.size() > 0) verificaOrigemCliente();

        } catch (Exception ex) {
            System.debug('Exception --> ' + ex);
        }
    }

    @testVisible
    private void verificaOrigemCliente(){
        this.sessoesDoMessagingOrigemWhatsApp = this.messagingSessionRepo.obterSessoesDoMessagingComLeadOrigemWhatsApp(this.workItemIds);

        if(this.sessoesDoMessagingOrigemWhatsApp.size() > 0){
            this.atribuirLead.atribuirNovoProprietarioLead(this.sessoesDoMessagingOrigemWhatsApp);
        }
    }

    private Boolean chatVendasAceitoPorAgente(AgentWork work){
        return (work.AcceptDateTime != null && oldRecordMap.get(work.Id).AcceptDateTime == null && work.OriginalQueueId == this.idFila);
    }

    private String obterIdFila(){
        return [SELECT Id FROM Group WHERE Type = 'Queue' AND Name = 'Chat - Vendas' LIMIT 1].Id;
    }
}