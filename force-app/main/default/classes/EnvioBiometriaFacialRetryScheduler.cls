public class EnvioBiometriaFacialRetryScheduler implements Schedulable {

    public static final String SCHEDULER_NOME = 'Retry Oportunidades Biometria ClearSales';
    private static final String BATCH_NOME = 'BatchEnvioBiometriaFacialRetry';

    public void execute(SchedulableContext sc) {

        abortarSchedulerFinalizada();
        
        if(novoBatchPodeSerExecutado()) {
            if (!Test.isRunningTest()) {
                Database.Batchable<sObject> instanciaDoBatch = (Database.Batchable<sObject>)System.Type.forName(BATCH_NOME).newInstance();
                Database.executeBatch(instanciaDoBatch, 1);
            }
        }
    }

    private void abortarSchedulerFinalizada() {

        List<CronTrigger> schedulerParaAbortar = [
            SELECT Id
            FROM CronTrigger
            WHERE CronJobDetail.Name =: SCHEDULER_NOME
        ];

        if (!schedulerParaAbortar.isEmpty()) {
            System.abortJob(schedulerParaAbortar[0].Id);
        }
    }

    private Boolean novoBatchPodeSerExecutado() {

        List<AsyncApexJob> batchsExistentes = [
            SELECT Id 
            FROM AsyncApexJob 
            WHERE JobType = 'BatchApex' 
            AND ApexClass.Name =: BATCH_NOME
            AND Status IN ('Preparing', 'Processing')
            LIMIT 1
        ];

        return batchsExistentes.isEmpty();
    }
}