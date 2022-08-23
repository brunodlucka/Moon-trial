@IsTest
public class MarcarReservaOmnibeesFacadeTest {
    public static QuartoTarifadoOmnibees criarQuartoTarifado () {
        QuartoTarifadoOmnibees quartoTarifado = new QuartoTarifadoOmnibees();

        quartoTarifado.definirIdDaTarifa(34613);
        quartoTarifado.definirIdDoQuarto(26997);

        return quartoTarifado;
    }

    private static void configurarCenarioValido () {
        insert MarcarReservaOmnibeesCalloutFixtures.criarConfiguracaoCriarReservaDeHotelOmnibees();
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoObterDisponibilidadeDeHoteisOmnibees();

        Test.setMock(HttpCalloutMock.class, MarcarReservaOmnibeesFacadeFixtures.criarMockDeSucesso());
    }

    @IsTest
    public static void deveMarcarReservaComDadosValidos () {
        configurarCenarioValido();
        
        MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeInput entrada = new MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeInput();

        Date hoje = Date.today();

        entrada.definirCodigoDoHotel(1054);
        entrada.definirDataDeCheckIn(hoje);
        entrada.definirDataDeCheckOut(hoje);
        entrada.definirHospedesDosQuartos(new List<HospedesOmnibees>());
        entrada.definirHospedesNomeadosDosQuartos(new List<HospedesNomeadosOmnibees>());
        entrada.definirQuartosTarifados(new List<QuartoTarifadoOmnibees>());

        MarcarReservaOmnibeesFacade facade = new MarcarReservaOmnibeesFacade(
            new MarcarReservaOmnibeesCallout(),
            new DisponibilidadeHoteisOmnibeesCallout()
        );

        Test.startTest();

        MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeOutput saida = facade.marcar(entrada);

        Test.stopTest();

        System.assertEquals('RES040664-1054', saida.obterNumeroDaReserva());
    }
}