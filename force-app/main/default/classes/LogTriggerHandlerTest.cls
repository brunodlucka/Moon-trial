@isTest
public class LogTriggerHandlerTest {
    @isTest
    public static void criarLogsParaTestarTriggerEHandler(){

        List<Log__c> logs = new List<Log__c>();

        Log__c log1 = new Log__c();
        log1.Tipo__c = 'Integração Omnibees';
        log1.Endpoint__c = 'callout:Omnibees/api/Pull/SendHotelRes';
        logs.add(log1);

        Log__c log2 = new Log__c();
        log2.Tipo__c = 'Exceção';
        logs.add(log2);

        Test.startTest();
            insert logs;
        Test.stopTest();
    }
}