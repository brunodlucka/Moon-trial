@isTest
public with sharing class AlterarReservaOmnibeesCalloutTest {
    
    @TestSetup
    public static void criarDados(){
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ObterReservasDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetBookings';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';

        Request_Parameters__c request2 = DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoObterDisponibilidadeDeHoteisOmnibees();
        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.Name = 'AlterarReservaDeHotelOmnibees';
        request3.Endpoint__c = '/api/Pull/SendHotelResModify';
        request3.Content_Type__c = 'application/json';
        request3.Method__c = 'POST';
        request3.TimeOut__c = 120000;
        request3.Named_Credential__c = 'Omnibees';

        Request_Parameters__c request4 = PesquisarHoteisCalloutOmnibeesFixtures.criarConfiguracaoPesquisarHoteisOmnibees();

        insert new List<Request_Parameters__c>{request, request2, request3, request4};
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoEmpresaQuantidadeMaximaDeHoteisPorPagina();
    }

    @isTest
    public static void executarAlteracaoTest() {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        Log log = new Log();
        AlterarReservaOmnibeesCallout alterarReservaCallout = new AlterarReservaOmnibeesCallout(log);

        Test.startTest();
        ObterReservaOmnibeesCallout.GetBookingsResponse obterReservaResponse = new ObterReservaOmnibeesCallout(log).obter('RES040380-1054');

        AlterarReservaOmnibeesCallout.Entrada entrada = montarEntrada(obterReservaResponse);
        entrada.isCommit = false;

        AlterarReservaOmnibeesCallout.SendHotelResModifyResponse responseIniciar = alterarReservaCallout.executar(entrada, 'Initiate');

        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesCommit');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);
        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        entrada.isCommit = true;
        AlterarReservaOmnibeesCallout.SendHotelResModifyResponse responseCommit = alterarReservaCallout.executar(entrada, 'Commit');

        Integer quantidadeDeCalloutEnviados = Limits.getCallouts();

        alterarReservaCallout.salvarLog();

        Test.stopTest();

        System.assert(responseIniciar.HotelResModifiesType != null);
        System.assert(!responseIniciar.HotelResModifiesType.HotelResModifies.isEmpty());
        System.assert(responseIniciar.alteracaoConcluidaComSucesso(false));
        System.assert(responseIniciar.obterValorAposTaxas() != null);
        System.assert(responseIniciar.obterRatePlan() != null);
        System.assert(!responseIniciar.obterTodosRatePlans().isEmpty());
        System.assert(responseIniciar.obterValorTotalReservaAposTaxas() != null);

        System.assert(responseCommit.alteracaoConcluidaComSucesso(true));

        System.assertEquals(3, quantidadeDeCalloutEnviados);
    }

    // Métodos auxiliares
    private static MultiHttpCalloutMock multiStaticMockResource() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockObterReserva = new StaticResourceCalloutMock();
        mockObterReserva.setStaticResource('PostObterReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetBookings', mockObterReserva);

        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);

        StaticResourceCalloutMock mockDispHotel = new StaticResourceCalloutMock();
        mockDispHotel.setStaticResource('GetHotelAvailResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetHotelAvail', mockDispHotel);

        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', PesquisarHoteisCalloutOmnibeesFixtures.criarMockDeSucesso());

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        return multiStaticMock;
    }

    private static AlterarReservaOmnibeesCallout.Entrada montarEntrada(AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse) {
        AlterarReservaOmnibeesCallout.Entrada entrada = new AlterarReservaOmnibeesCallout.Entrada();
        entrada.roomStays = montarRoomStaysComNovosRoomRates(obterReservaResponse);
        entrada.codigoDoHotel = 1053;
        entrada.numeroDaReserva = 'RES051263-1053';
        entrada.transactionIdentifier = obterReservaResponse.obterTransactionIdentifier();
        entrada.guestCountsType = obterReservaResponse.obterGuestCountsType();
        entrada.resGuests = obterReservaResponse.obterHospedesNomeados();

        return entrada;
    }

    private static List<OmnibeesData.RoomStay> montarRoomStaysComNovosRoomRates(AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse) {
        List<OmnibeesData.RoomStay> roomStaysReturn = new List<OmnibeesData.RoomStay>();

        for(OmnibeesData.RoomStay roomStay : obterReservaResponse.obterRoomStays()) {
            for(OmnibeesData.RoomRate novoRoomRate : montarNovosRoomRates(obterReservaResponse)) {
                roomStay.RoomRates = null;
                roomStay.RoomRates = new List<OmnibeesData.RoomRate>{novoRoomRate};
            }
            roomStaysReturn.add(roomStay);
        }
        return roomStaysReturn;
    }

    private static List<OmnibeesData.RoomRate> montarNovosRoomRates(AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse) {
        List<OmnibeesData.RoomRate> novosRoomRates = new List<OmnibeesData.RoomRate>();

        for(OmnibeesData.RoomRate roomRate : obterReservaResponse.obterRoomStays().get(0).obterRoomRates()) {
            roomRate.EffectiveDate = Date.newInstance(2022, 10, 10);
            roomRate.ExpireDate = Date.newInstance(2022, 10, 15);
            novosRoomRates.add(roomRate);
        }
        return novosRoomRates;
    }
}