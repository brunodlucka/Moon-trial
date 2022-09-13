@IsTest
public class MarcarReservaOmnibeesFacadeFixtures {
    private static StaticResourceCalloutMock criarMockDeDisponibilidadeDeHoteis () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('ObterDisponibilidadeHoteisDoisAdultosDuasCriancas');

        return mock;
    }

    public static StaticResourceCalloutMock criarMockDeReserva () {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('MarcarReservaOmnibeesSucesso');

        return mock;
    }

    public static StaticResourceCalloutMock criarMockDeObterReserva() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();

        mock.setStatusCode(200);
        mock.setStaticResource('PostObterReservaOmnibeesResource');

        return mock;
    }

    public static MultiHttpCalloutMock criarMockDeSucesso () {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        mock.addRequestMock('callout:Omnibees/api/Pull/GetHotelAvail', criarMockDeDisponibilidadeDeHoteis());
        mock.addRequestMock('callout:Omnibees/api/Pull/SendHotelRes', criarMockDeReserva());
        mock.addRequestMock('callout:Omnibees/api/Pull/GetBookings', criarMockDeObterReserva());

        return mock;
    }
}