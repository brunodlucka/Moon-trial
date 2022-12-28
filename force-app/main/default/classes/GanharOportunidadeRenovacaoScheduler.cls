/**
 * @Author: Bruno Pereira
 * @Descrição: Classe Scheduler que efetua a criação de Oportunidades 
 *             de Renovação.
 * @Data: 29/03/2022
 */


public class GanharOportunidadeRenovacaoScheduler implements Database.Batchable<SObject>, Schedulable{
    List<Opportunity> oportunidadesRenovacao = new List<Opportunity>();
    OpportunityRepository optRepo = new OpportunityRepository();
    ContractRepository contratosRepo = new ContractRepository();
    SObjectRepository sObjectRepo = new SObjectRepository();
    Integer quantidadeRegistrosProcessadosNesseBatch = ConfiguracaoEmpresaUtils.obterBatchSizeCriacaoDeOppRenovacaoScheduler();


    public void execute(SchedulableContext sc) {
        Database.executeBatch(this,quantidadeRegistrosProcessadosNesseBatch);
    }

    public List<Opportunity> start(Database.BatchableContext bc) {
        return optRepo.oportunidadesRenovacaoQueEncerraramOntem();
    }

    public void execute(Database.BatchableContext bc, List<Opportunity> scope) {
        try{
            for(Opportunity opt : scope) { 
                opt.StageName = OpportunityPickListsValues.FECHADOGANHO;
                opt.Bypass_Validacao__c = true;
                oportunidadesRenovacao.add(opt);
            }

            if(oportunidadesRenovacao.isEmpty())
                return;

            List<Database.SaveResult> resultados = sObjectRepo.atualizar(oportunidadesRenovacao, false);
            SObjectRepository.CustomSaveResult customSaveResult = sObjectRepo.getCustomSaveResult(resultados);

            new Log().execucaoAgendada(GanharOportunidadeRenovacaoScheduler.class.getName(), customSaveResult);
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc){
        System.debug('Batchs Finalizado as: ' + Datetime.now());
    }
}