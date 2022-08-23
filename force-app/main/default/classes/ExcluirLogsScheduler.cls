global class ExcluirLogsScheduler implements Schedulable{

    global void execute(SchedulableContext ctx) {
        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasArmazenamentoLog();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);
        List<Log__c> logs = [Select CreatedById From Log__c where CreatedDate <= :dataDeValidacao];

        Database.delete(logs, false);
    }

}