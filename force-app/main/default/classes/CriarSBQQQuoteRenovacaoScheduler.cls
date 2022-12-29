/**
 * @Author: Bruno Pereira
 * @Descrição: Classe Scheduler que efetua a criação de Oportunidades 
 *             de Renovação.
 * @Data: 29/03/2022
 */
public class CriarSBQQQuoteRenovacaoScheduler implements Database.Batchable<SObject>, Schedulable{
    List<Contract> contratosFilhos = new List<Contract>();
    ContractRepository contratosRepo = new ContractRepository();
    SObjectRepository sObjectRepo = new SObjectRepository();
    Integer quantidadeRegistrosProcessadosEmGanharOportunidadeRenovacaoScheduler = ConfiguracaoEmpresaUtils.obterBatchSizeGanharOppRenovacaoScheduler();

    public void execute(SchedulableContext sc) {
        Database.executeBatch(this,quantidadeRegistrosProcessadosEmGanharOportunidadeRenovacaoScheduler);
    }

    public List<Contract> start(Database.BatchableContext bc) {
        return contratosRepo.contratosEncerrandoHoje();
    }

    public void execute(Database.BatchableContext bc, List<Contract> scope){
        try{
            for (Contract contrato : scope) {
                contrato.SBQQ__RenewalQuoted__c = true;
                contratosFilhos.add(contrato);
            }

            if(contratosFilhos.isEmpty())
                return;

            List<Database.SaveResult> resultados = sObjectRepo.atualizar(contratosFilhos, false);
            SObjectRepository.CustomSaveResult customSaveResult = sObjectRepo.getCustomSaveResult(resultados);

            new Log().execucaoAgendada(CriarSBQQQuoteRenovacaoScheduler.class.getName(), customSaveResult);
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc){
        GanharOportunidadeRenovacaoScheduler batch = new GanharOportunidadeRenovacaoScheduler();
        Database.executeBatch(batch, quantidadeRegistrosProcessadosEmGanharOportunidadeRenovacaoScheduler);
    }
}