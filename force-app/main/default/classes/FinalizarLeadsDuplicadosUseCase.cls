public class FinalizarLeadsDuplicadosUseCase {
    
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;
    private UserRepository userRepository;
    private OpportunityRepository opportunityRepository;
    private LeadRepository leadRepository;
    private User usuarioIntegracao;

    public FinalizarLeadsDuplicadosUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
        this.userRepository = new UserRepository();
        this.opportunityRepository = new OpportunityRepository();
        this.leadRepository = new LeadRepository();
    }

    public void executar() {
        System.debug('FinalizarLeadsDuplicadosUseCase:executar');
        for(Opportunity opt : newRecordList){

            System.debug('FinalizarLeadsDuplicadosUseCase:for - OptId = '+ opt.Name + ' Origem = '+ opt.Origem_da_Oportunidade__c);
            
            if(oportunidadeEhDeOrigemSite(opt)){
                tratarLeadsAbertos(opt);
            }
            
        }
    }

    public Boolean oportunidadeEhDeOrigemSite(Opportunity opt){
        return opt.Origem_da_Oportunidade__c == OpportunityPickListsValues.SITE;
    }

    public void tratarLeadsAbertos(Opportunity opt) {
        String opEmail = opportunityRepository.obterEmailDaOportunidade(opt.Id);

        System.debug('FinalizarLeadsDuplicadosUseCase:tratarLeadsAbertos json = '+JSON.serialize(opEmail));
        List<Lead> leads = leadRepository.obterLeadsAbertosParaOEmail(opEmail);

        System.debug('FinalizarLeadsDuplicadosUseCase:tratarLeadsAbertos = leads size = '+ leads.size());

        for(Lead lead : leads){

            System.debug('FinalizarLeadsDuplicadosUseCase:tratarLeadsAbertos:leadId = '+ lead.Id + ' Proprietario_do_Lead__c = '+ lead.Proprietario_do_Lead__c);

            lead.Status = LeadPickListsValues.STATUS_FECHADO_NAO_CONVERTIDO;
            lead.Motivo_do_Insucesso__c = LeadPickListsValues.MOTIVO_INSUCESSO_OPORTUNIDADE_CRIADA_SITE;

            if ( proprietarioDoLeadEhDeUmaFila(lead) ){
                lead.OwnerId = obterUsuarioIntegracao().Id;
            }

            System.debug('FinalizarLeadsDuplicadosUseCase:before update = '+ lead);

            update lead;

        }
        
    }

    public boolean proprietarioDoLeadEhDeUmaFila(Lead lead) {
        return lead.Proprietario_do_Lead__c != null && lead.Proprietario_do_Lead__c.toLowercase().contains('fila');
    }

    public User obterUsuarioIntegracao(){
        if ( usuarioIntegracao == null){
            usuarioIntegracao = userRepository.obterUsuarioParaFinalizarCaso();
        }

        return usuarioIntegracao;
    }

}