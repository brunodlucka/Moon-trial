@isTest
public class VindiUtilsTest {
    
   @isTest
    public static void bancosUtilizadosPelaMontrealDevemTerCodigoBancarioVindiTest() {
        System.assertEquals(VindiUtils.ITAU_CODE ,VindiUtils.obterPaymentMethodsCodeDo('itau'));
        System.assertEquals(VindiUtils.BANCO_DO_BRASIL_CODE ,VindiUtils.obterPaymentMethodsCodeDo('banco_do_brasil'));
        System.assertEquals(VindiUtils.SANTANDER_CODE ,VindiUtils.obterPaymentMethodsCodeDo('santander'));
        System.assertEquals(VindiUtils.BRADESCO_CODE ,VindiUtils.obterPaymentMethodsCodeDo('bradesco'));
        System.assertEquals(VindiUtils.CAIXA_CODE ,VindiUtils.obterPaymentMethodsCodeDo('caixa'));
        System.assertEquals(VindiUtils.BANCO_DE_BRASILIA_CODE ,VindiUtils.obterPaymentMethodsCodeDo('banco_de_brasilia'));
        System.assertEquals(VindiUtils.PIX_CODE , 'pix');
        System.assertEquals(VindiUtils.CASH_CODE , 'cash');
    }

}