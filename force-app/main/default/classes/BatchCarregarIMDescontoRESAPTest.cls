@isTest
public class BatchCarregarIMDescontoRESAPTest {
    
    @isTest
    public static void deveExecutarBatchComSucessoTest() {
        Test.startTest();
        BatchCarregarIMDescontoRESAP job = new BatchCarregarIMDescontoRESAP();
        String CRON_EXP = '20 30 8 10 2 ?';
        String jobId = System.schedule('Job - carregar IM de desconto RESAP', CRON_EXP, job);
        Test.stopTest();

        CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id =: jobId];
        Assert.isNotNull(ct);
    }
}