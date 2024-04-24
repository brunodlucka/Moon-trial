@isTest
public class ReRunWebHookVindiEventHandlerTest {
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
    }

    @isTest 
    public static void deveRegistrarEventoDePlataformaReRunWebHookVindiComSucesso() {
        ReRun_WebHook_Vindi__e event = new ReRun_WebHook_Vindi__e();
        event.Tentativa__c = 1;
        event.TipoWebHook__c = WebHookEventType.CHARGE_REJECTED;
        event.CustomerId__c = '1260087';
        event.JSONWebHook__c = '{"charge":{"payment_method":{"type":"PaymentMethod::CreditCard","public_name":"Cartão de crédito"},"last_transaction":{"gateway_message":"Transação não permitida"},"due_at":"2024-04-25T02:59:59.000Z","customer":{"id":"1894520"},"bill":{"id":"12880070"},"attempt_count":1,"amount":"499.24"}}';

        Test.startTest();
        Database.SaveResult saveResult = EventBus.publish(event);
        Test.stopTest();

        Assert.isTrue(saveResult.isSuccess());
    }
}