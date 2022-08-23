/**
 * @Author: Bruno Pereira
 * @Descrição: Classe Scheduler que efetua a criação de Oportunidades 
 *             de Renovação.
 * @Data: 23/03/2022
 */
global class CriarOportunidadeRenovacaoScheduler implements Database.Batchable<SObject>, Schedulable {
    List<Contract> contratosFilhos = new List<Contract>();
    ContractRepository contratosRepo = new ContractRepository();
    Integer quantidadeRegistrosProcessadosNesseBatch = ConfiguracaoEmpresaUtils.obterBatchSizeCriacaoDeOppRenovacaoScheduler();
    Integer quantidadeRegistrosProcessadosEmCriarSBQQQuoteRenovacaoScheduler = ConfiguracaoEmpresaUtils.obterBatchSizeCriacaoSBQQQuoteRenovacaoScheduler();
    SObjectRepository sObjectRepo = new SObjectRepository();

    public void execute(SchedulableContext sc) {
        Database.executeBatch(this,quantidadeRegistrosProcessadosNesseBatch);
    }

    public List<Contract> start(Database.BatchableContext bc) {
        return contratosRepo.contratosA29DiasDoVencimento();
    }

    public void execute(Database.BatchableContext bc, List<Contract> scope) {
        try {
            for (Contract contrato : scope) {
                contrato.SBQQ__RenewalForecast__c = true;
                contratosFilhos.add(contrato);
            }

            if(contratosFilhos.isEmpty())
                return;

            List<Database.SaveResult> resultados = sObjectRepo.atualizar(contratosFilhos, false);
            SObjectRepository.CustomSaveResult customSaveResult = sObjectRepo.getCustomSaveResult(resultados);

            new Log().execucaoAgendada(CriarOportunidadeRenovacaoScheduler.class.getName(), customSaveResult);
        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc){
        CriarSBQQQuoteRenovacaoScheduler batch = new CriarSBQQQuoteRenovacaoScheduler();
        Database.executeBatch(batch, quantidadeRegistrosProcessadosEmCriarSBQQQuoteRenovacaoScheduler);
    }
}