public class AtribuirLeadNaSessaoDoMsgUseCase {

    List<Lead> leadsParaAtualizarList;
    List<Task> tasksParaAtualizarList;
    Map<Id,Id> leadProprietarioMap;
    TaskRepository taskRepo;
    Set<Id> leadIds;
    
    public void atribuirNovoProprietarioLead(List<MessagingSession> sessoesDoMessagingOrigemWhatsApp){

        this.leadsParaAtualizarList = new List<Lead>();
        this.tasksParaAtualizarList = new List<Task>();
        this.leadProprietarioMap = new Map<Id,Id>();
        this.taskRepo = new TaskRepository();
        this.leadIds = new Set<Id>();

        for (MessagingSession session : sessoesDoMessagingOrigemWhatsApp) {
            Lead lead = new Lead();
            lead.Id = session.LeadId;
            lead.OwnerId = session.OwnerId;
            lead.Status = LeadPickListsValues.STATUS_CONTATADO;

            this.leadsParaAtualizarList.add(lead);
            this.leadProprietarioMap.put(session.LeadId,session.OwnerId);
        }

        atribuirNovoProprietarioTask();
        atualizarRegistros();

    }

    private void atribuirNovoProprietarioTask(){
        
        this.leadIds = this.leadProprietarioMap.keySet();
        this.tasksParaAtualizarList = this.taskRepo.obterTasksPorLeadIds(this.leadIds);

        for(Task task : this.tasksParaAtualizarList){
            task.OwnerId = this.leadProprietarioMap.get(task.WhoId);
        }

    }

    private void atualizarRegistros(){
        if(this.leadsParaAtualizarList.size() > 0 ) taskRepo.atualizar(this.leadsParaAtualizarList);
        if(this.tasksParaAtualizarList.size() > 0 ) taskRepo.atualizar(this.tasksParaAtualizarList);
    }
}