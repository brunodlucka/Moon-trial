public class ValidarAdimplenciaDeReativacaoUseCase implements Queueable, Finalizer, Database.AllowsCallouts {

    List<Opportunity> oportunidadesParaChecarAdimplencia = new List<Opportunity>();
    List<Opportunity> oportunidadesParaAnaliseDeCredito = new List<Opportunity>();

    public ValidarAdimplenciaDeReativacaoUseCase(
        List<Opportunity> oportunidadesParaChecarAdimplencia, 
        List<Opportunity> oportunidadesParaAnaliseDeCredito
    ) {
        this.oportunidadesParaChecarAdimplencia = oportunidadesParaChecarAdimplencia;
        this.oportunidadesParaAnaliseDeCredito = oportunidadesParaAnaliseDeCredito;
    }

    public void execute(QueueableContext context) {

        ControleAdimplenciaVindiUseCase controleAdimplenciaVindiUseCase = new ControleAdimplenciaVindiUseCase();
        List<Opportunity> oportunidadesParaPerderPorInadimplencia = new List<Opportunity>();

        for (Opportunity oportunidade : oportunidadesParaChecarAdimplencia) {

            Boolean adimplente = controleAdimplenciaVindiUseCase.consultarPeloCPF(oportunidade.CPF__c);

            if (adimplente) {

                oportunidadesParaAnaliseDeCredito.add(oportunidade);

            } else {

                oportunidadesParaPerderPorInadimplencia.add(oportunidade);
            }
        }

        if (oportunidadesParaPerderPorInadimplencia.size() > 0) {
            perderOportunidadesPorInadimplencia(oportunidadesParaPerderPorInadimplencia);
        }

        if (oportunidadesParaAnaliseDeCredito.size() > 0) {
            System.attachFinalizer(this);
        }
    }

    public void perderOportunidadesPorInadimplencia(List<Opportunity> oportunidadesParaPerderPorInadimplencia) {

        List<Opportunity> oportunidadesParaAtualizar = new List<Opportunity>();

        for (Opportunity oportunidade : oportunidadesParaPerderPorInadimplencia) {
            Opportunity oportunidadeParaAtualizar = new Opportunity();
            oportunidadeParaAtualizar.Id = oportunidade.Id;
            oportunidadeParaAtualizar.StageName = OpportunityPickListsValues.FECHADOPERDIDO;
            oportunidadeParaAtualizar.Motivo_do_Insucesso__c = OpportunityPickListsValues.CPF_COM_VALORES_EM_ABERTO;
            oportunidadeParaAtualizar.Bypass_Validacao__c = true;
            oportunidadeParaAtualizar.Description = 'Oportunidade perdida, CPF com valores em aberto junto a Montreal. Favor, regularizar pendências.';

            oportunidadesParaAtualizar.add(oportunidadeParaAtualizar);
        }

        update oportunidadesParaAtualizar;
    }

    public void execute(System.FinalizerContext context) {
        System.enqueueJob(new AnaliseCreditoClearSaleUseCase(oportunidadesParaAnaliseDeCredito));        
    }
}