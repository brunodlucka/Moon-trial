@isTest
public class PerderOportunidadePendenteJobTest {
        
    @isTest
    public static void deveAgendarJobDePerdaDeOportunidadeInativaComSucessoTest() {
        Empresa__c param = new Empresa__c();
        param.Name = 'DiasOportunidadePendente';
        param.Valor__c = '1';
        insert param;
        
        Test.startTest();
        PerderOportunidadePendenteJob job = new PerderOportunidadePendenteJob();
        String CRON_EXP = '20 30 8 10 2 ?';
        String jobId = System.schedule('Perder Oportunidade Inativa Job', CRON_EXP, job);
        Test.stopTest();

        CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id =: jobId];
        Assert.isNotNull(ct);
    }
}