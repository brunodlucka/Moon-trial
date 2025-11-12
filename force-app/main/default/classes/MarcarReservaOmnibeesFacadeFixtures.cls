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

    public static MultiHttpCalloutMock criarMockDeSucesso (String IdVindi) {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('GetBillsResource'); 
        mock.addRequestMock('callout:Omnibees/api/Pull/GetHotelAvail', criarMockDeDisponibilidadeDeHoteis());
        mock.addRequestMock('callout:Omnibees/api/Pull/SendHotelRes', criarMockDeReserva());
        mock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id='+IdVindi+'+AND+status!=paid+AND+status!=canceled&per_page=50', mock2);

        return mock;
    }


    public static MultiHttpCalloutMock criarMockDeSucesso () {
        MultiHttpCalloutMock mock = new MultiHttpCalloutMock();

        mock.addRequestMock('callout:Omnibees/api/Pull/GetHotelAvail', criarMockDeDisponibilidadeDeHoteis());
        mock.addRequestMock('callout:Omnibees/api/Pull/SendHotelRes', criarMockDeReserva());

        return mock;
    }
}