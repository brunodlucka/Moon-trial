global class ExcluirLogsScheduler implements Schedulable, Database.Batchable<SObject> {

    public List<Log__c> start(Database.BatchableContext bc) {
        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasArmazenamentoLog();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);
        return [Select CreatedById From Log__c where CreatedDate <= :dataDeValidacao LIMIT 50000];
    }

    public void execute(Database.BatchableContext bc, List<Log__c> logs) {
        Database.DeleteResult[] resultados = Database.delete(logs, false);

        for(Database.DeleteResult resultado : resultados) {
            if (!resultado.isSuccess()) {
                for(Database.Error err : resultado.getErrors()) {
                    System.debug('Erro ocorrido:');
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    System.debug('Campo causador: ' + err.getFields());
                }
            }
        }
    }

    public void finish(Database.BatchableContext bc){
        System.debug('Finalizou batch de exclusão de logs.');
    }

    global void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 2500);
    }
}