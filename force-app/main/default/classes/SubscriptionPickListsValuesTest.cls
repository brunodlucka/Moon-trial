@isTest
public class SubscriptionPickListsValuesTest {
    @isTest
    public static void acertarConstantesTest() {
        System.assertEquals(SubscriptionPickListsValues.ATIVO, 'Ativo');
        System.assertEquals(SubscriptionPickListsValues.CANCELADO_POR_UPGRADE, 'Cancelado por Upgrade');
        System.assertEquals(SubscriptionPickListsValues.CANCELADO_POR_DOWNGRADE, 'Cancelado por Downgrade');
        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_CREDITO, 'Cancelamento voluntário crédito');
        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_DEBITO, 'Cancelamento voluntário débito');
        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_QUITADO, 'Cancelamento voluntário quitado');
        System.assertEquals(SubscriptionPickListsValues.RENEWABLE, 'Renewable');
        System.assertEquals(SubscriptionPickListsValues.ONETIME, 'One-time');
        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_CREDITO_INVOLUNTARIO, 'Cancelamento involuntário crédito');
        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_DEBITO_INVOLUNTARIO, 'Cancelamento involuntário débito');
        System.assertEquals(SubscriptionPickListsValues.CANCELAMENTO_QUITADO_INVOLUNTARIO, 'Cancelamento involuntário quitado');
        System.assertEquals(SubscriptionPickListsValues.CANCELADO_POR_MIGRACAO, 'Cancelado por migração de plano');
    }
}