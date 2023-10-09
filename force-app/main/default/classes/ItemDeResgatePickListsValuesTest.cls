@IsTest
public class ItemDeResgatePickListsValuesTest {
    @IsTest
    public static void deveConterDadosValidos () {
        System.assertEquals('Hospedagem', ItemDeResgatePickListsValues.ITEM_HOSPEDAGEM);
        System.assertEquals('Confirmado', ItemDeResgatePickListsValues.STATUS_CONFIRMADO);
        System.assertEquals('Cancelado', ItemDeResgatePickListsValues.STATUS_CANCELADO);
    }
}