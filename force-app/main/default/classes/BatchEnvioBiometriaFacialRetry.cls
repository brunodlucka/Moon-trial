public class BatchEnvioBiometriaFacialRetry implements Database.Batchable<sObject>, Database.AllowsCallouts {

    public List<Opportunity> start(Database.BatchableContext bc) {
        System.debug('Entrei no start do batch');
        List<Opportunity> oportunidades = new OpportunityRepository().obterOportunidadesParaRetryClearSales();
        System.debug('Oportunidades apanhadas::: ' + oportunidades);
        System.debug('Oportunidades apanhadas size::: ' + oportunidades.size());
        return oportunidades;
    }

    public void execute(Database.BatchableContext bc, List<Opportunity> oportunidades) {

        System.debug('Entrei no execute do batch');

        System.debug('Oportunidades no execute size::: ' + oportunidades.size());
        System.debug('Oportunidades no execute::: ' + oportunidades);

        for (Opportunity oportunidade : oportunidades) {
            System.enqueueJob(new EnvioBiometriaFacialUseCase(oportunidade));
        }
    }

    public void finish(Database.BatchableContext bc) {

        System.debug('Entrei no finish do batch');

        Datetime dataAtual = Datetime.now();
        Datetime intervalo = dataAtual.addMinutes(10); //lembrar de ajustar de novo isso aqui
        Integer hora = dataAtual.hour();

        // String jobName = 'Retry Oportunidades Biometria ClearSales';
        String cronExpression = '' + intervalo.second() + ' ' + intervalo.minute() + ' ' + intervalo.hour() + ' ' + intervalo.day() + ' ' + intervalo.month() + ' ? ' + intervalo.year();
        System.debug('Cron Expression::: ' + cronExpression);

        String jobName = Test.isRunningTest() ? 'Teste' : EnvioBiometriaFacialRetryScheduler.SCHEDULER_NOME;
        

        // hora >= 8 && hora <= 23
        if(hora >= 8 && hora <= 23) {
            System.debug('Entrei para dar chain');
            System.schedule(jobName, cronExpression, new EnvioBiometriaFacialRetryScheduler());   
        } else {
            // 0 0 13 * * ?
            intervalo = dataAtual.addHours(8);
            cronExpression = '0 0 8 * * ?';
            System.debug('Cron Expression 2::: ' + cronExpression);
            System.schedule(jobName, cronExpression, new EnvioBiometriaFacialRetryScheduler());
        }
    }
}