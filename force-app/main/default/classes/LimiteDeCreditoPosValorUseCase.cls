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
                calcularNovoLimite(oportunidade);
            }
        }
    }

    private void calcularNovoLimite(Opportunity oportunidade){

        Boolean deveConsultarCartaoNaVindi = false;

        if(oportunidade.Amount > oportunidade.Limite_de_Credito__c){
            oportunidade.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
            return;
        }else {

            switch on oportunidade.Forma_de_Pagamento__c {
                when OpportunityPickListsValues.BB_REALIZA {
                    oportunidade.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
                    return;
                }
                when OpportunityPickListsValues.PIX {
                    oportunidade.Carencia__c = '1 parcela';
                }
                when OpportunityPickListsValues.CARTAO_CREDITO {

                    deveConsultarCartaoNaVindi = true;

                    switch on oportunidade.Recorrencia__c {
                        when OpportunityPickListsValues.ANUAL_CARTAO_CREDITO {
                            oportunidade.Carencia__c = '1 parcela';
                        }
                        when OpportunityPickListsValues.MENSAL {
                            
                        }
                    }
                }
                when OpportunityPickListsValues.DEBITO_CONTA {
                   
                }
            }

            if(deveConsultarCartaoNaVindi){

            }else {
                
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