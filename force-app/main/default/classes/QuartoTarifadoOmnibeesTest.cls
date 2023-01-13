@isTest
public class QuartoTarifadoOmnibeesTest {
	
    @isTest
    public static void devePreencherPropriedadesDoObjetoTest() {
        QuartoTarifadoOmnibees qto = new QuartoTarifadoOmnibees();
        qto.definirDataDeCheckIn(DateTime.newInstance(2022, 1, 31, 14, 0, 0));
        qto.definirDataDeCheckOut(DateTime.newInstance(2022, 2, 1, 14, 0, 0));
        qto.definirIdDaTarifa(22);
        qto.definirIdDoQuarto(55);
        qto.definirPolitica('Cancelamento');
        qto.definirRegimeAlimentacao('Café da manhã');
        qto.definirQuantidadeDeAdultos(2);
        qto.definirQuantidadeDeCriancas(1);
        qto.definirAmountIncludingMarkup(false);
        qto.definirAmountIsPackage(false);
        qto.definirRoomStayCandidateRPH(0);
        qto.definirQuantidadeDeQuartos(1);
            
        System.assertEquals(DateTime.newInstance(2022, 1, 31, 14, 0, 0), qto.obterDataDeCheckIn());
        System.assertEquals(DateTime.newInstance(2022, 2, 1, 14, 0, 0), qto.getDataDeCheckout());
        System.assertEquals(22, qto.obterIdDaTarifa());
        System.assertEquals(55, qto.obterIdDoQuarto());
        System.assertEquals('Cancelamento', qto.obterPolitica());
        System.assertEquals('Café da manhã', qto.obterRegimeAlimentacao());
        System.assertEquals(false, qto.obterAmountIncludingMarkup());
        System.assertEquals(false, qto.obterAmountIsPackage());
        System.assertEquals(2, qto.obterQuantidadeDeAdultos());
        System.assertEquals(1, qto.obterQuantidadeDeCriancas());
        System.assertEquals(1, qto.obterQuantidadeDeQuartos());
        System.assertEquals(0, qto.obterRoomStayCandidateRPH());
    }
}