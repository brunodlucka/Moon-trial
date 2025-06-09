@isTest
public class BatchCartaDeCreditoExpiradaTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        carta.Valor_inicial__c = 100;
        carta.Data_de_emissao__c = Date.today().addMonths(-3).addDays(-1);
        insert carta;
    }

    // @isTest
    // public static void testePorQueryPadrao(){

    //     Test.startTest();
    //         BatchCartaDeCreditoExpirada batchInstance = new BatchCartaDeCreditoExpirada();
    //         Database.executeBatch(batchInstance);
    //     Test.stopTest();

    //     Resgate__c resgate = [SELECT Id FROM Resgate__c LIMIT 1];

    //     System.assertEquals(true, resgate != null);
    // }

    
    @isTest
    public static void testePorQueryPersonalizada(){

        String query = 'SELECT Id, CriadoResgatePorExpiracao__c, Valor_disponivel__c, Conta__c FROM Carta_de_Credito__c';

        Test.startTest();
            BatchCartaDeCreditoExpirada batchInstance = new BatchCartaDeCreditoExpirada(query);
            Database.executeBatch(batchInstance);
        Test.stopTest();

        Resgate__c resgate = [SELECT Id FROM Resgate__c LIMIT 1];

        System.assertEquals(true, resgate != null);
    }
}