global class ExcluirLogsScheduler implements Schedulable, Database.Batchable<SObject> {

    private String query;

    public ExcluirLogsScheduler(String query) {
        this.query = query;
    }

    public ExcluirLogsScheduler() {}

    public Database.QueryLocator start(Database.BatchableContext bc) {

        if (query == null){
            query = 'SELECT Id FROM Log__c WHERE DataDeValidade__c <= YESTERDAY LIMIT 200000';
        }

        return Database.getQueryLocator(query);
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

        LogRepository logRepo = new LogRepository();
        Log__c log = logRepo.obterLogDeControle();

        System.debug('[ExcluirLogsScheduler] [FINISH] -> log de controle -> ' + log);

        Boolean logsForamExcluidos = logRepo.existemLogsNaLixeira();

        System.debug('[ExcluirLogsScheduler] [FINISH] -> logsForamExcluidos -> ' + logsForamExcluidos);

        if(log != null && logsForamExcluidos){

            System.debug('[ExcluirLogsScheduler] [FINISH] -> Entrou no IF.');

            log.DataDaUltimaExclusao__c = Date.today();
            logRepo.atualizar(log);

            System.debug('[ExcluirLogsScheduler] [FINISH] -> log -> ' + log);
        }
    }

    global void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 2000);
    }
}