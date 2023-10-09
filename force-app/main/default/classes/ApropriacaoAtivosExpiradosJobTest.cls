@isTest
public class ApropriacaoAtivosExpiradosJobTest {

    @isTest
    public static void deveAgendarJobDeApropriacaoDeAtivosExpiradosComSucessoTest() {
        Test.startTest();
        ApropriacaoAtivosExpiradosJob job = new ApropriacaoAtivosExpiradosJob();
        String CRON_EXP = '20 30 8 10 2 ?';
        String jobId = System.schedule('Apropriação de ativos expirados Job', CRON_EXP, job);
        Test.stopTest();

        CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id =: jobId];
        Assert.isNotNull(ct);
    }
}