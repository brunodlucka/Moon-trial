@isTest
public class CartaDeCreditoPickListsValuesTest {
   
    @isTest
    public static void acertarConstantesTest() {
        // Origem__c
        System.assertEquals('Cancelamento', CartaDeCreditoPickListsValues.CANCELAMENTO);
        System.assertEquals('Redução de diárias', CartaDeCreditoPickListsValues.REDUCAO_DIARIAS);
        System.assertEquals('Upgrade de plano', CartaDeCreditoPickListsValues.UPGRADE_PLANO);
        System.assertEquals('Downgrade de plano', CartaDeCreditoPickListsValues.DOWNGRADE_PLANO);
        System.assertEquals('Indicações', CartaDeCreditoPickListsValues.INDICACOES);
<<<<<<< HEAD
        System.assertEquals('Abatimento Inadimplência', CartaDeCreditoPickListsValues.ABATIMENTO_INADIMPLENCIA);
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        // Origem__c

        // Status__c
        System.assertEquals('Válida', CartaDeCreditoPickListsValues.VALIDA);
        // Status__c
    }
}