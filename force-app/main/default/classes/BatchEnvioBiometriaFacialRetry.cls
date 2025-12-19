public class BatchEnvioBiometriaFacialRetry implements Database.Batchable<sObject>, Database.AllowsCallouts {

    public List<Opportunity> start(Database.BatchableContext bc) {
        
        List<Opportunity> oportunidades = new OpportunityRepository().obterOportunidadesParaRetryClearSales();
        return oportunidades;
    }

    public void execute(Database.BatchableContext bc, List<Opportunity> oportunidades) {

        for (Opportunity oportunidade : oportunidades) {
            System.enqueueJob(new EnvioBiometriaFacialUseCase(oportunidade));
        }
    }

    public void finish(Database.BatchableContext bc) {

        Datetime dataAtual = Datetime.now();
        Datetime intervalo = dataAtual.addMinutes(10);
        Integer hora = dataAtual.hour();

        String cronExpression = '' + intervalo.second() + ' ' + intervalo.minute() + ' ' + intervalo.hour() + ' ' + intervalo.day() + ' ' + intervalo.month() + ' ? ' + intervalo.year();
        String jobName = Test.isRunningTest() ? 'Teste' : EnvioBiometriaFacialRetryScheduler.SCHEDULER_NOME;

        if(hora >= 8 && hora <= 23) {
            System.schedule(jobName, cronExpression, new EnvioBiometriaFacialRetryScheduler());   
        } else {
            intervalo = dataAtual.addHours(8);
            cronExpression = '0 0 8 * * ?';
            System.schedule(jobName, cronExpression, new EnvioBiometriaFacialRetryScheduler());
        }
    }
}