public class PreAnaliseDeCreditoUseCase {

    public Map<Id, Opportunity> mapaDeOportunidadesAntigas;
    public List<Opportunity> listaDeOportunidadesNovas;

    public PreAnaliseDeCreditoUseCase(
        Map<Id, Opportunity> mapaDeOportunidadesAntigas, 
        List<Opportunity> listaDeOportunidadesNovas
    ) {
        this.mapaDeOportunidadesAntigas = mapaDeOportunidadesAntigas;
        this.listaDeOportunidadesNovas = listaDeOportunidadesNovas;
    }

    public void executar() {

        List<Opportunity> oportunidadesParaChecarAdimplencia = new List<Opportunity>();
        List<Opportunity> oportunidadesParaAnaliseDeCredito = new List<Opportunity>();

        for (Opportunity oportunidadeNova : listaDeOportunidadesNovas) {

            if (devePassarPorValidacaoDeAdimplencia(oportunidadeNova)) {

                oportunidadesParaChecarAdimplencia.add(oportunidadeNova);         

            } else if (estaEmAnaliseDeCredito(oportunidadeNova)) {

                oportunidadesParaAnaliseDeCredito.add(oportunidadeNova);
            }
            
        }

        if (oportunidadesParaChecarAdimplencia.size() > 0 || oportunidadesParaAnaliseDeCredito.size() > 0) {
                
                System.enqueueJob(
                    new ValidarAdimplenciaDeReativacaoUseCase(
                        oportunidadesParaChecarAdimplencia, 
                        oportunidadesParaAnaliseDeCredito
                    )
                );
        }        
    }

    private Boolean devePassarPorValidacaoDeAdimplencia(Opportunity oportunidadeNova) {
        return (oportunidadeNova.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO
                && oportunidadeNova.StageName == OpportunityPickListsValues.PRE_ANALISE_CREDITO
                && mapaDeOportunidadesAntigas.get(oportunidadeNova.Id).StageName != OpportunityPickListsValues.PRE_ANALISE_CREDITO)
                && oportunidadeNova.CPF__c != null;
    }

    private Boolean estaEmAnaliseDeCredito(Opportunity oportunidadeNova) {
        return  mapaDeOportunidadesAntigas.get(oportunidadeNova.Id).StageName != oportunidadeNova.StageName &&
               ((oportunidadeNova.StageName == OpportunityPickListsValues.ANALISE_CREDITO &&
                 oportunidadeNova.ClearSale_Score_Geral__c == null) || oportunidadeNova.StageName == OpportunityPickListsValues.PRE_ANALISE_CREDITO);
    }
}