@isTest
public class AccountPickListsValuesTest {

    @isTest
    public static void acertarConstantesTest() {
        System.assertEquals(AccountPickListsValues.ATIVO, 'Ativo');

        System.assertEquals(AccountPickListsValues.CLIENTE, 'Cliente');
        System.assertEquals(AccountPickListsValues.PROSPECT, 'Prospect');
        System.assertEquals(AccountPickListsValues.EX_CLIENTE, 'Ex-Cliente');
    }
}