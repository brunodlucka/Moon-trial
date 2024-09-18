@isTest
public class TipoDocumentoSAPPickListValuesTest {

    @isTest
    public static void acertarConstantesTest() {
        System.assertEquals(TipoDocumentoSAPPickListValues.PARCELA, 'Parcela');
        System.assertEquals(TipoDocumentoSAPPickListValues.PEDIDO_COMPRA, 'Pedido de compra');
        System.assertEquals(TipoDocumentoSAPPickListValues.PEDIDO_VENDA, 'Pedido de venda');
    }
}