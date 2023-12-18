@IsTest
public class MarcarReservaOmnibeesFacadeTest {
    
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
        entrada.definirHospedesDosQuartos(new List<HospedesOmnibees>{criarHospede()});
        entrada.definirHospedesNomeadosDosQuartos(new List<HospedesNomeadosOmnibees>{criarHospedeNomeado()});
        entrada.definirQuartosTarifados(new List<QuartoTarifadoOmnibees>{criarQuartoTarifado()});

        MarcarReservaOmnibeesFacade facade = new MarcarReservaOmnibeesFacade(
            new MarcarReservaOmnibeesCallout(),
            new DisponibilidadeHoteisOmnibeesCallout()
        );

        Test.startTest();

        MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeOutput saida = facade.marcar(entrada);

        Test.stopTest();

        System.assertEquals('RES040664-1054', saida.obterNumeroDaReserva());
    }

    private static HospedesNomeadosOmnibees criarHospedeNomeado() {
        HospedesNomeadosOmnibees hospede = new HospedesNomeadosOmnibees();

        AdultoNomeadoOmnibees adulto = new AdultoNomeadoOmnibees();
        adulto.definirNome('Adulto principal');
        adulto.definirPrincipal(true);

        AdultoNomeadoOmnibees adulto2 = new AdultoNomeadoOmnibees();
        adulto2.definirNome('Adulto 1');
        adulto2.definirPrincipal(false);

        hospede.definirAdultos(new List<AdultoNomeadoOmnibees>{adulto, adulto2});

        CriancaNomeadaOmnibees crianca = new CriancaNomeadaOmnibees();
        crianca.definirNome('Criança 1');
        crianca.definirIdade(5);

        CriancaNomeadaOmnibees crianca2 = new CriancaNomeadaOmnibees();
        crianca2.definirNome('Criança 2');
        crianca2.definirIdade(5);

        hospede.definirCriancas(new List<CriancaNomeadaOmnibees>{crianca, crianca2});

        return hospede;
    }

    private static HospedesOmnibees criarHospede() {
        HospedesOmnibees hospede = new HospedesOmnibees();
        hospede.definirAdultos(2);

        CriancaOmnibees crianca = new CriancaOmnibees();
        crianca.definirIdade(5);

        CriancaOmnibees crianca2 = new CriancaOmnibees();
        crianca2.definirIdade(5);

        hospede.definirCriancas(new List<CriancaOmnibees>{crianca, crianca2});

        return hospede;
    }

    private static QuartoTarifadoOmnibees criarQuartoTarifado () {
        QuartoTarifadoOmnibees quartoTarifado = new QuartoTarifadoOmnibees();

        quartoTarifado.definirIdDaTarifa(34613);
        quartoTarifado.definirIdDoQuarto(26997);
        quartoTarifado.definirQuantidadeDeAdultos(2);
        quartoTarifado.definirQuantidadeDeCriancas(2);
		quartoTarifado.definirRoomStayCandidateRPH(0);
        quartoTarifado.definirTotalAfterTax(1969.28);

        return quartoTarifado;
    }
}