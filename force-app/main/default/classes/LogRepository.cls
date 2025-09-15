public class LogRepository extends AbstractRepository {
    
    public Boolean existemLogsNaLixeira(){

        List<Log__c> logs = [SELECT Id FROM Log__c WHERE IsDeleted = TRUE LIMIT 1 ALL ROWS];
        system.debug('logs size -> ' + logs.size());

        if(logs.size() > 0) return true;
        return false;
    }

    public Log__c obterLogDeControle(){
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Log__c.getRecordTypeInfosByDeveloperName();
        Id GESTAO_BACKUP = tipoDeRegistroPorNome.get('GestaoDeBackup').getRecordTypeId();

        List<Log__c> log = [SELECT Id, DataDaUltimaExclusao__c, DataDoEsvaziamentoDaLixeira__c, DataDoUltimoBackup__c FROM Log__c WHERE RecordTypeId = :GESTAO_BACKUP LIMIT 1];
        system.debug('log log -> ' + log);
        if(log.size() > 0) return log[0];
        return null;

    }
}