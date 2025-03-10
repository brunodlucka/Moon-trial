public with sharing class AtualizarLeadAposFechamentoDeOppUseCase {

    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;
    LeadRepository leadRepo;

    String fechadoGanho = OpportunityPickListsValues.FECHADOGANHO;
    String fechadoPerdido = OpportunityPickListsValues.FECHADOPERDIDO;
    String convertido = LeadPickListsValues.STATUS_FECHADO_CONVERTIDO;
    String naoConvertido = LeadPickListsValues.STATUS_FECHADO_NAO_CONVERTIDO;

    public AtualizarLeadAposFechamentoDeOppUseCase(Map<Id, Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
        this.leadRepo = new LeadRepository();
    }

    public void executar() {

        Map<Id, String> leadStatusMap = new Map<Id, String>();

        for (Opportunity opp : newRecordList) {

            Opportunity oldOpp = oldRecordMap.get(opp.Id);

            if (oportunidadeGanhaOuPerdida(opp, oldOpp)) {

                if (opp.StageName == fechadoGanho) {
                    leadStatusMap.put(opp.Lead__c, convertido);
                } else {
                    leadStatusMap.put(opp.Lead__c, naoConvertido);
                }
            }
        }

        if (!leadStatusMap.isEmpty()) {
            atualizarLeads(leadStatusMap);
        }
    }

    public Boolean oportunidadeGanhaOuPerdida(Opportunity opp, Opportunity oldOpp) {
        return (opp.StageName == fechadoGanho && oldOpp.StageName != fechadoGanho) || 
        (opp.StageName == fechadoPerdido && oldOpp.StageName != fechadoPerdido);
    }

    public void atualizarLeads(Map<Id, String> leadStatusMap) {

        List<Lead> leadsParaAtualizar = new List<Lead>();

        for (Lead lead : [SELECT Id, Status FROM Lead WHERE Id IN: leadStatusMap.keySet()]) {

            if (leadStatusMap.get(lead.Id) == naoConvertido) {
                lead.Motivo_do_Insucesso__c = 'Oportunidade fechada perdida';
            }
            
            lead.Status = leadStatusMap.get(lead.Id);
            leadsParaAtualizar.add(lead);
        }

        leadRepo.atualizar(leadsParaAtualizar);
    }
}