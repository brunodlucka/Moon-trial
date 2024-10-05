@isTest
public class BatchExecutarMigracaoPlanoTest {

    @isTest
    public static void deveExecutarBatchComSucessoTest() {
        Test.startTest();
        BatchExecutarMigracaoPlano batch = new BatchExecutarMigracaoPlano();
        Id batchJobId = Database.executeBatch(batch, 1);
        Test.stopTest();

        AsyncApexJob job = [SELECT Id FROM AsyncApexJob WHERE Id =: batchJobId];
        Assert.isNotNull(job);
    }
}