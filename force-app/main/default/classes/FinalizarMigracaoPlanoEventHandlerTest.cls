@isTest
public class FinalizarMigracaoPlanoEventHandlerTest {
    @isTest
    public static void deveDispararEventoDePlataformaComSucessoTest() {
        FinalizarMigracaoPlano__e event = new FinalizarMigracaoPlano__e();
        event.AssinaturaAtual__c = 'fake_id';
        event.AssinaturaNova__c = 'fake_id';
        event.Caso__c = 'fake_id';

        Test.startTest();
        Database.SaveResult saveResult = EventBus.publish(event);
        Test.stopTest();

        Assert.isTrue(saveResult.isSuccess());
    }
}