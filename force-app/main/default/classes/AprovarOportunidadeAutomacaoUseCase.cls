public without sharing class AprovarOportunidadeAutomacaoUseCase {
    
    public Map<Id, Opportunity> mapaOportunidadeAntiga;
    public List<Opportunity> listaOportunidadeNova;

    public AprovarOportunidadeAutomacaoUseCase(Map<Id,Opportunity> mapaOportunidadeAntiga, List<Opportunity> listaOportunidadeNova) {
        this.mapaOportunidadeAntiga = mapaOportunidadeAntiga;
        this.listaOportunidadeNova = listaOportunidadeNova;
    }

    public void executar() {
        List<String> oportunidadeIds = new List<String>();
        List<Opportunity> oportunidadesParaAprovar = new List<Opportunity>();
        Log log = new Log();
        
        for (Opportunity oportunidade : listaOportunidadeNova) {
            if(deveExecutarFluxo(oportunidade)){
                Opportunity oportunidadeParaAtualizar = new Opportunity();
                oportunidadeParaAtualizar.Id = oportunidade.Id;
                oportunidadeParaAtualizar.Parecer_do_Analista__c = OpportunityPickListsValues.APROVADO;
                oportunidadesParaAprovar.add(oportunidadeParaAtualizar);
                oportunidadeIds.add(oportunidade.Id);
            }   
        }

        if(oportunidadeIds.size() > 0){

            update oportunidadesParaAprovar;

            List<ProcessInstanceWorkitem> processInstanceWorkitemLista = [SELECT Id, ProcessInstanceId, ProcessInstance.TargetObjectId 
                                                                            FROM ProcessInstanceWorkitem 
                                                                            WHERE ProcessInstance.TargetObjectId IN :oportunidadeIds];

            if(processInstanceWorkitemLista.size() > 0){


                try {
                    aprovarOportunidades(processInstanceWorkitemLista);
                } catch (Exception ex) {
                    log.excecao(ex);
                }
            }
        }
    }

    private void aprovarOportunidades(List<ProcessInstanceWorkitem> processInstanceWorkitemLista){

        Map<String,String> oportunidadesAprovadas = new Map<String,String>();

        for (ProcessInstanceWorkitem workItem : processInstanceWorkitemLista) {

            String idOportunidade = workItem.ProcessInstance.TargetObjectId;

            if(!oportunidadesAprovadas.containsKey(idOportunidade)){

                oportunidadesAprovadas.put(idOportunidade, idOportunidade);

                Approval.ProcessWorkitemRequest approveRequest = new Approval.ProcessWorkitemRequest();
                approveRequest.setComments('Aprovando via automação de Análise de Crédito!');
                approveRequest.setAction('Approve');
                approveRequest.setWorkitemId(workItem.Id);
                Approval.ProcessResult approvalResult = Approval.process(approveRequest);

            }
        }

    }

    private Boolean deveExecutarFluxo(Opportunity oportunidade){

        return oportunidade.StageName == OpportunityPickListsValues.ANALISE_CREDITO &&
               oportunidade.ScoreBiometrico__c != mapaOportunidadeAntiga.get(oportunidade.Id).ScoreBiometrico__c &&
        (
            oportunidade.ScoreBiometrico__c == OpportunityPickListsValues.ALTA_PROBABILIDADE
            ||  
            oportunidade.ScoreBiometrico__c == OpportunityPickListsValues.MEDIA_PROBABILIDADE
        )         
        &&               
        (
            oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO
            ||  
            oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO
        );
    }
}