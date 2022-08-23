@isTest
public class QuartoTarifadoOmnibeesTest {
	
    @isTest
    public static void devePreencherPropriedadesDoObjetoTest() {
        QuartoTarifadoOmnibees qto = new QuartoTarifadoOmnibees();
        qto.definirDataDeCheckIn(DateTime.newInstance(2022, 1, 31, 14, 0, 0));
        qto.definirDataDeCheckOut(DateTime.newInstance(2022, 2, 1, 14, 0, 0));
        qto.definirIdDaTarifa(22);
        qto.definirIdDoQuarto(55);
            
        System.assertEquals(DateTime.newInstance(2022, 1, 31, 14, 0, 0), qto.obterDataDeCheckIn());
        System.assertEquals(DateTime.newInstance(2022, 2, 1, 14, 0, 0), qto.getDataDeCheckout());
        System.assertEquals(22, qto.obterIdDaTarifa());
        System.assertEquals(55, qto.obterIdDoQuarto());
    }
}