@isTest
public class LogRepositoryTest {
    @TestSetup
    static void makeData(){
        List<Log__c> logs = new List<Log__c>();
        for (Integer i = 0; i < 10; i++) {
            logs.add(new Log__c());
        }
        insert logs;

        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Log__c.getRecordTypeInfosByDeveloperName();
        Id GESTAO_BACKUP = tipoDeRegistroPorNome.get('GestaoDeBackup').getRecordTypeId();

        Log__c log = new Log__c();
        log.RecordTypeId = GESTAO_BACKUP;
        log.Tipo__c = 'BackUp';
        insert log;
    }

    @isTest 
    public static void obterLogDeControleTeste(){
        LogRepository logRepo = new LogRepository();

        Test.startTest();
            Log__c logControle = logRepo.obterLogDeControle();
        Test.stopTest();

        Assert.isNotNull(logControle);
    }

    @isTest 
    public static void existemLogsNaLixeira(){

        LogRepository logRepo = new LogRepository();
        List<Log__c> logs = [SELECT Id FROM Log__c LIMIT 5];
        
        Test.startTest();
            delete logs;
            Boolean logsNaLixeira = logRepo.existemLogsNaLixeira();
        Test.stopTest();
    }
}