@isTest
public class CriarCartaDeCreditoSAPSchedulerTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(false);
        conta.Type = AccountPickListsValues.CLIENTE;
        insert conta;

        Carta_de_Credito__c carta = new Carta_de_Credito__c(
            Conta__c = conta.Id
        );
        insert carta;
    }

    @isTest
    public static void deveAgendarJobComSucesso() {
        Test.startTest();
        CriarCartaDeCreditoSAPScheduler job = new CriarCartaDeCreditoSAPScheduler();
        String CRON_EXP = '20 30 8 10 2 ?';
        String jobId = System.schedule('CriarCartaDeCreditoSAPScheduler', CRON_EXP, job);
        Test.stopTest();

        CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id =: jobId];
        Assert.isNotNull(ct);
    }

    @isTest
    public static void deveExecutarJobComSucesso() {
        Test.startTest();
        Id batchJobId = Database.executeBatch(new CriarCartaDeCreditoSAPScheduler(true));
        Test.stopTest();

        AsyncApexJob job = [SELECT Id FROM AsyncApexJob WHERE Id =: batchJobId];
        Assert.isNotNull(job);
    }
}