@isTest
private class BatchEmptyRecycleBinLogTest {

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
    static void testBatchHardDelete() {
        
        List<Log__c> logs = [SELECT Id FROM Log__c WHERE Tipo__c <> 'BackUp'];
        delete logs;

        List<Log__c> deletados = [
            SELECT Id FROM Log__c WHERE IsDeleted = TRUE ALL ROWS
        ];

        System.assertEquals(10, deletados.size(), 'Registros devem estar na lixeira');

        Test.startTest();
            BatchEmptyRecycleBinLog batch = new BatchEmptyRecycleBinLog();
            Database.executeBatch(batch);
        Test.stopTest();
    }
}