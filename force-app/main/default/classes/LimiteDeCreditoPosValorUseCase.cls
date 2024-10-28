public class LimiteDeCreditoPosValorUseCase {
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public LimiteDeCreditoPosValorUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for (Opportunity oportunidade : newRecordList) {
            if(devePassarPeloFluxo(oportunidade)){
                validarAdimplencia(oportunidade.Id, oportunidade.CPF__c);
            }
        }
    }

    private Boolean devePassarPeloFluxo(Opportunity oportunidade){
        return oportunidade.Amount != null 
            && oldRecordMap.get(oportunidade.Id).Amount == null
            && oportunidade.Limite_de_Credito__c != null 
            && (oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO
            ||  oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO);
    }
}