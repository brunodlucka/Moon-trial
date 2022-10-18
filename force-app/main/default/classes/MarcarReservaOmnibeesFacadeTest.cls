@IsTest
public class MarcarReservaOmnibeesFacadeTest {
    public static QuartoTarifadoOmnibees criarQuartoTarifado () {
        QuartoTarifadoOmnibees quartoTarifado = new QuartoTarifadoOmnibees();

        quartoTarifado.definirIdDaTarifa(34613);
        quartoTarifado.definirIdDoQuarto(26997);

        return quartoTarifado;
    }
    
    @TestSetup
    static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ObterReservasDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetBookings';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;

        Empresa__c configuracao = new Empresa__c();
        configuracao.Name = 'QtdMaximaDeHoteisPorPagina';
        configuracao.Valor__c = '50';
        insert configuracao;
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