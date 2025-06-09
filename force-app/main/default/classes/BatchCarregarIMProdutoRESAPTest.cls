@isTest
public class BatchCarregarIMProdutoRESAPTest {

    @isTest
    public static void deveExecutarBatchComSucessoTest() {
        Test.startTest();
        BatchCarregarIMProdutoRESAP job = new BatchCarregarIMProdutoRESAP();
        String CRON_EXP = '20 30 8 10 2 ?';
        String jobId = System.schedule('Job - carregar IM de produto RESAP', CRON_EXP, job);
        Test.stopTest();

        CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id =: jobId];
        Assert.isNotNull(ct);
    }
}