@isTest
public class GerarInvoiceComplementoEventHandlerTest {

    @TestSetup
    static void makeData(){
        Resgate__c reserva = new Resgate__c();
        insert reserva;
    }

    @isTest
    public static void deveDispararOPlatformEventDaGeracaoDoPDFCartaDeCreditoTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        GerarInvoiceComplementoReserva__e event = new GerarInvoiceComplementoReserva__e();
        event.ResgateId__c = reserva.Id;

        Test.startTest();
        Database.SaveResult saveResult = EventBus.publish(event);
        Test.stopTest();

        Assert.isTrue(saveResult.isSuccess());
    }
}