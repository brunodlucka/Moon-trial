@isTest
public class ExcluirLogsSchedulerTest {

    @TestSetup
    static void makeData(){
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Log__c.getRecordTypeInfosByDeveloperName();
        Id GESTAO_BACKUP = tipoDeRegistroPorNome.get('GestaoDeBackup').getRecordTypeId();

        Log__c log = new Log__c();
        log.RecordTypeId = GESTAO_BACKUP;
        log.Tipo__c = 'BackUp';
        insert log;

        Log__c logParaExcluir = new Log__c();
        logParaExcluir.DataDeValidade__c = Date.today().addDays(-5);
        insert logParaExcluir;
    }

    @isTest static void deleteLogsBatchTest() {

        Test.startTest();
            Database.executeBatch(new ExcluirLogsScheduler());
        Test.stopTest();

        List<Log__c> logs = [SELECT Id FROM Log__c WHERE Tipo__c != 'BackUp'];
        System.assertEquals(0, logs.size());

    }

    @isTest static void deleteLogScheduleTest() {

        String CRON_EXP = '0 0 15 ? * FRI *';

        Test.startTest();
        String jobId = System.schedule('Excluir logs', CRON_EXP, new ExcluirLogsScheduler());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        Test.stopTest();
    }
}