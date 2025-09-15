@isTest
public class OrquestradorRotinaDeLogsSchedulerTest {
    
    @TestSetup
    static void makeData(){
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Log__c.getRecordTypeInfosByDeveloperName();
        Id GESTAO_BACKUP = tipoDeRegistroPorNome.get('GestaoDeBackup').getRecordTypeId();

        Log__c log = new Log__c();
        log.RecordTypeId = GESTAO_BACKUP;
        log.Tipo__c = 'BackUp';
        log.DataDaUltimaExclusao__c = Date.today().addDays(-5);
        log.DataDoUltimoBackup__c = Date.today().addDays(-1);
        log.DataDoEsvaziamentoDaLixeira__c = Date.today();
        insert log;
    }

    @isTest
    public static void metodoExecuteTeste(){

        Log__c log = [SELECT Id, DataDaUltimaExclusao__c, DataDoUltimoBackup__c, DataDoEsvaziamentoDaLixeira__c FROM Log__c LIMIT 1];

        Test.startTest();
            new OrquestradorRotinaDeLogsScheduler().execute(null);

            log.DataDoUltimoBackup__c = Date.today().addDays(5);
            update log;

            new OrquestradorRotinaDeLogsScheduler().execute(null);
        Test.stopTest();
    }
}