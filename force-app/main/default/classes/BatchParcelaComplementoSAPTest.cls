@isTest
public class BatchParcelaComplementoSAPTest {
    
    @isTest
    public static void deveExecutarBatchParcelaComplementoSAPComSucessoTest() {
        Resgate__c reserva = new Resgate__c();
        reserva.RecordTypeId = ResgateTipoDeRegistro.RESERVA;
        reserva.ValorComplemento__c = 100;
        reserva.ValorComplementoSemMargem__c = 100;
        reserva.QuantidadeParcelasComplemento__c = 2;
        insert reserva;

        Test.startTest();
        BatchParcelaComplementoSAP job = new BatchParcelaComplementoSAP();
        String CRON_EXP = '20 30 8 10 2 ?';
        String jobId = System.schedule('Job - Integração de parcela do complemento de reserva', CRON_EXP, job);
        Test.stopTest();

        CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id =: jobId];
        Assert.isNotNull(ct);
    }
}