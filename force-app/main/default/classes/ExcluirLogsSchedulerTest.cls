@isTest
public class ExcluirLogsSchedulerTest {

    @isTest static void deleteLogsBatchTest() {
        cadastrarParametroDeEmpresaParaQuantidadeDeDiasDeArmazenamentoDeLog();
        gerarCargaDeLogsLegadosParaTeste();

        AggregateResult aggregate = [SELECT count(id) Total FROM Log__c];
        Integer totalLogs = (Integer)aggregate.get('Total');
        System.assertEquals(5000, totalLogs, 'Deveria ter 5 mil logs cadastrados');

        Test.startTest();
        Database.executeBatch(new ExcluirLogsScheduler(), 5000);
        Test.stopTest();

        aggregate = [SELECT count(id) Total FROM Log__c];
        totalLogs = (Integer)aggregate.get('Total');
        System.assertEquals(0, totalLogs, 'O processo de exclusão de logs deveria ter excluído todos os logs');

    }

    @isTest static void deleteLogScheduleTest() {

        String CRON_EXP = '0 0 15 ? * FRI *';

        Test.startTest();
        String jobId = System.schedule('Excluir logs', CRON_EXP, new ExcluirLogsScheduler());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        Test.stopTest();
    }

    static void gerarCargaDeLogsLegadosParaTeste() {
        Integer quantidadeLogs = 5000;

        List<Log__c> logs = new List<Log__c>();
        for(Integer quantidade = 0; quantidade < quantidadeLogs; quantidade ++) {
            Log__c log = new Log__c();
            logs.add(log);
        }
        insert logs;

        /*Simulando logs gerados 30 dias atrás */
        for(Log__c log : logs) {
            Test.setCreatedDate(log.Id, System.now().addDays(-30));
        }
    }

    static void cadastrarParametroDeEmpresaParaQuantidadeDeDiasDeArmazenamentoDeLog() {
        Empresa__c config = new Empresa__c();
        config.Name = 'DiasArmazenamentoLog';
        config.Valor__c = '20';
        insert config;
    }
}