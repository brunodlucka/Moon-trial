public class PerderOppPorInadimplenciaUseCase {
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public PerderOppPorInadimplenciaUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {

        for (Opportunity oportunidade : newRecordList) {
            if(devePassarPorValidacao(oportunidade)){
                validarAdimplencia(oportunidade.Id, oportunidade.CPF__c);
            }
        }
    }

    private boolean devePassarPorValidacao(Opportunity oportunidade){
        return (oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO
                && oportunidade.StageName == OpportunityPickListsValues.PRE_ANALISE_CREDITO
                && oldRecordMap.get(oportunidade.Id).StageName != OpportunityPickListsValues.PRE_ANALISE_CREDITO)
                && oportunidade.CPF__c != null;
    }

    @future(callout=true)
    public static void validarAdimplencia(String oportunidadeId, String CPF) {

        ControleAdimplenciaVindiUseCase controleAdimplenciaVindiUseCase = new ControleAdimplenciaVindiUseCase();
           
        Boolean adimplente = controleAdimplenciaVindiUseCase.consultarPeloCPF(CPF);

        if(!adimplente){
            Opportunity oportunidade = new Opportunity();
            oportunidade.Id = oportunidadeId;
            oportunidade.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
            oportunidade.Motivo_do_Insucesso__c = OpportunityPickListsValues.CPF_COM_VALORES_EM_ABERTO;
            oportunidade.Bypass_Validacao__c = true;
            oportunidade.Description = 'Oportunidade perdida, CPF com valores em aberto junto a Montreal. Favor, regularizar pendências.';
            update oportunidade;
        }
        
    }
}