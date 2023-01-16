@isTest
public  class CartaDeCancInvoluntarioSchedulerTest {

    @TestSetup
    public static void criarDados(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = testUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Carta_de_Credito__c cartaCredito = TestUtils.criarCartaDeCredito(caso, 500);
        insert cartaCredito;
    }
    
    @isTest
    public static void executarTest() {
        // Seconds Minutes Hours Day_of_month Month Day_of_week optional_year
        String CRON_EXP = '0 0 15 ? * FRI *';

        Test.startTest();
        String jobId = System.schedule('CartaDeCancelamentoInvoluntarioScheduler', CRON_EXP, new CartaDeCancelamentoInvoluntarioScheduler());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Test.stopTest();

        System.assert(ct != null);
    }
}