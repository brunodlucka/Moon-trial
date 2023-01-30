@isTest
public class ObterReservaOmnibeesCalloutTest {

    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'ObterReservasDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetBookings';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;
    }

    @isTest
    public static void obterReservaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostObterReservaOmnibeesResource');
        Test.setMock(HttpCalloutMock.class, mock);

        ObterReservaOmnibeesCallout callout = new ObterReservaOmnibeesCallout(new Log());

        Test.startTest();
        ObterReservaOmnibeesCallout.GetBookingsResponse response = callout.obter('RES040380-1054');
        callout.salvarLog();
        Integer quantidadeDeCalloutEnviados = Limits.getCallouts();
        Test.stopTest();

        System.assert(response.obterDetalhesDaReserva() != null, 'Deveria ter retornado os detalhes da reserva');
        System.assert(!response.HotelReservationsType.HotelReservations.isEmpty(), 'A lista de HotelReservations não deveria ser vazia');

        System.assertEquals(1054, response.obterDetalhesDaReserva().obterCodigoDoHotel());
        System.assertEquals(Datetime.newInstanceGmt(2022, 10, 15, 0, 0, 0), response.obterDetalhesDaReserva().obterDataDeCheckIn());
        System.assertEquals(Datetime.newInstanceGmt(2022, 10, 20, 0, 0, 0), response.obterDetalhesDaReserva().obterDataDeCheckOut());
        System.assertEquals(539.96, response.obterValorAposTaxas());
        System.assert(!response.obterRoomRates().isEmpty());
        System.assert(!response.obterHospedesNomeados().isEmpty());
        System.assert(!response.obterRoomStays().isEmpty());
        System.assert(!response.obterGuestCountsType().GuestCounts.isEmpty());
        System.assertEquals('c75a07ff-f76d-4e97-889d-33bc1ea5e325', response.obterTransactionIdentifier());
    }

    @isTest
    public static void reservaNaoEncontradaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostObterReservaOmnibeesFailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        ObterReservaOmnibeesCallout callout = new ObterReservaOmnibeesCallout(new Log());

        Test.startTest();
        ObterReservaOmnibeesCallout.GetBookingsResponse response = callout.obter('RES040380-10aa');
        callout.salvarLog();
        Integer quantidadeDeCalloutEnviados = Limits.getCallouts();
        Test.stopTest();

        System.assert(response.obterDetalhesDaReserva() == null, 'Não deveria ter retornado os detalhes da reserva');

        System.assertEquals(1, quantidadeDeCalloutEnviados);
    }
}