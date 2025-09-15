global class OrquestradorRotinaDeLogsScheduler implements Schedulable {

    public LogRepository logRepo = new LogRepository();

    global void execute(SchedulableContext ctx) {

        Log__c logControle = obterLogDeControle();

        System.debug('[OrquestradorRotinaDeLogsScheduler] - logControle -> ' + logControle);

        if(logControle != null){

            if(logControle.DataDaUltimaExclusao__c > logControle.DataDoUltimoBackup__c){
                System.debug('[OrquestradorRotinaDeLogsScheduler] - DataDaUltimaExclusao__c É MAIOR QUE DataDoUltimoBackup__c');
                return;
            } 

            if(logControle.DataDoEsvaziamentoDaLixeira__c < logControle.DataDoUltimoBackup__c){

                System.debug('[OrquestradorRotinaDeLogsScheduler] - DataDoEsvaziamentoDaLixeira__c É MENOR QUE DataDoUltimoBackup__c');
                orquestrarEsvaziamentoDaLixeira();

            }else {
                System.debug('[OrquestradorRotinaDeLogsScheduler] - DataDoEsvaziamentoDaLixeira__c É MAIOR QUE DataDoUltimoBackup__c');
                Boolean lixeiraVazia = lixeiraEstaVazia();
                System.debug('[OrquestradorRotinaDeLogsScheduler] - Lixeira está vazia? -> ' + lixeiraVazia);
                if(lixeiraVazia) orquestrarNovaExclusaoDeLogs();

            }
        }
    }

    private void orquestrarNovaExclusaoDeLogs(){

        System.debug('[OrquestradorRotinaDeLogsScheduler] - [orquestrarNovaExclusaoDeLogs]');

        ExcluirLogsScheduler logsScheduler = new ExcluirLogsScheduler();
        Database.executeBatch(logsScheduler,2000);
    }

    private void orquestrarEsvaziamentoDaLixeira(){

         System.debug('[OrquestradorRotinaDeLogsScheduler] - [orquestrarEsvaziamentoDaLixeira]');

        BatchEmptyRecycleBinLog batchRecycleBin = new BatchEmptyRecycleBinLog();
        Database.executeBatch(batchRecycleBin);        
    }

    private Boolean lixeiraEstaVazia(){
    return !logRepo.existemLogsNaLixeira();
    }

    private Log__c obterLogDeControle(){
        return logRepo.obterLogDeControle();
    }

}