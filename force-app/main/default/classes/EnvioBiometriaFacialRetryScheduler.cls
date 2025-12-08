public class EnvioBiometriaFacialRetryScheduler implements Schedulable {

    public static final String SCHEDULER_NOME = 'Retry Oportunidades Biometria ClearSales';
    private static final String BATCH_NOME = 'BatchEnvioBiometriaFacialRetry';

    public void execute(SchedulableContext sc) {

        System.debug('Entrei no execute da Schedulable');

        abortarSchedulerFinalizada();
        System.debug('Novo batch pode ser executado? - ' + novoBatchPodeSerExecutado());
        
        if(!Test.isRunningTest() && novoBatchPodeSerExecutado()) {
            System.debug('Entrou para instanciar o batch e executá-lo');
            // Database.executeBatch(new BatchRetryOportunidadeClearSales(), 1);
            Database.Batchable<sObject> instanciaDoBatch = (Database.Batchable<sObject>)System.Type.forName(BATCH_NOME).newInstance();
            Database.executeBatch(instanciaDoBatch, 1);
        }
    }

    private void abortarSchedulerFinalizada() {

        System.debug('Executando abortarSchedulerFinalizada');

        List<CronTrigger> schedulerParaAbortar = [
            SELECT Id
            FROM CronTrigger
            WHERE CronJobDetail.Name =: SCHEDULER_NOME
        ];

        System.debug('Scheduler para abortar::: ' + schedulerParaAbortar);

        if (!schedulerParaAbortar.isEmpty()) {
            System.debug('Entrou para abortar a scheduler finalizada');
            System.abortJob(schedulerParaAbortar[0].Id);
        }
    }

    private Boolean novoBatchPodeSerExecutado() {

        System.debug('Executando novoBatchPodeSerExecutado');

        List<AsyncApexJob> batchsExistentes = [
            SELECT Id 
            FROM AsyncApexJob 
            WHERE JobType = 'BatchApex' 
            AND ApexClass.Name =: BATCH_NOME
            AND Status IN ('Preparing', 'Processing')
            LIMIT 1
        ];

        System.debug('Batchs existentes::: ' + batchsExistentes);

        return batchsExistentes.isEmpty();
    }
}