@IsTest
public class MarcarReservaOmnibeesCalloutTest {
    public static HospedesNomeadosOmnibees criarHospedesNomeadosDoQuartoComDoisAdultosDuasCriancas () {
        HospedesNomeadosOmnibees hospedesNomeados = new HospedesNomeadosOmnibees();

        AdultoNomeadoOmnibees adultoPrincipal = new AdultoNomeadoOmnibees();

        adultoPrincipal.definirPrincipal(true);
        adultoPrincipal.definirNome('João da Silva');

        AdultoNomeadoOmnibees adultoDependente = new AdultoNomeadoOmnibees();

        adultoDependente.definirPrincipal(false);
        adultoDependente.definirNome('Maria da Silva');

        hospedesNomeados.definirAdultos(new List<AdultoNomeadoOmnibees> {
            adultoPrincipal,
            adultoDependente
        });

        CriancaNomeadaOmnibees crianca1 = new CriancaNomeadaOmnibees();

        crianca1.definirIdade(10);
        crianca1.definirNome('Guilherme da Silva');

        CriancaNomeadaOmnibees crianca2 = new CriancaNomeadaOmnibees();

        crianca2.definirIdade(12);
        crianca2.definirNome('Ana da Silva');

        hospedesNomeados.definirCriancas(new List<CriancaNomeadaOmnibees> {
            crianca1,
            crianca2
        });

        return hospedesNomeados;
    }

    public static MarcarReservaOmnibeesCallout.QuartoParaReserva criarQuartoParaReserva () {
        MarcarReservaOmnibeesCallout.QuartoParaReserva quartoParaReserva = new MarcarReservaOmnibeesCallout.QuartoParaReserva();

        OmnibeesData.RatePlan ratePlan = new OmnibeesData.RatePlan();
        OmnibeesData.RoomType roomType = new OmnibeesData.RoomType();
        OmnibeesData.RoomRate roomRate = new OmnibeesData.RoomRate();

        OmnibeesData.Total total = new OmnibeesData.Total();

        total.setAmountBeforeTax(100.0);
        total.setAmountAfterTax(300.0);

        roomRate.setTotal(total);

        quartoParaReserva.definirRatePlan(ratePlan);
        quartoParaReserva.definirRoomType(roomType);
        quartoParaReserva.definirRoomRate(roomRate);
        
        return quartoParaReserva;
    }

    @IsTest
    public static void deveCriarRequisicaoComDadosValidos () {
        MarcarReservaOmnibeesCallout.Input entrada = new MarcarReservaOmnibeesCallout.Input();

        entrada.definirMoeda(37);
        entrada.definirCodigoDoHotel(1001);

        entrada.definirHospedesNomeadosDosQuartos(new List<HospedesNomeadosOmnibees> {
            criarHospedesNomeadosDoQuartoComDoisAdultosDuasCriancas()
        });

        entrada.definirQuartosParaReserva(new List<MarcarReservaOmnibeesCallout.QuartoParaReserva> {
            criarQuartoParaReserva()
        });

        MarcarReservaOmnibeesCallout.MarcarReservaOmnibeesRequestBuilder criador = new MarcarReservaOmnibeesCallout.MarcarReservaOmnibeesRequestBuilder(entrada);

        MarcarReservaOmnibeesCallout.MarcarReservaOmnibeesRequest requisicao = criador.criar();

        List<OmnibeesData.HotelReservation> hotelReservations = requisicao.HotelReservationsType.HotelReservations;

        System.assertEquals(1, hotelReservations.size());

        OmnibeesData.HotelReservation hotelReservation = requisicao.HotelReservationsType.HotelReservations[0];

        Datetime agora = Datetime.now();
        
        System.assert(agora >= hotelReservation.CreateDateTime);
        System.assert(agora >= hotelReservation.LastModifyDateTime);

        System.assertEquals(hotelReservation.CreateDateTime, hotelReservation.LastModifyDateTime);
        
        OmnibeesData.Total total = requisicao.HotelReservationsType.HotelReservations[0].ResGlobalInfo.Total;

        System.assertEquals(100.0, total.AmountBeforeTax);
        System.assertEquals(300.0, total.AmountAfterTax);
        System.assertEquals(false, total.AmountIsPackage);
        System.assertEquals(false, total.AmountIncludingMarkup);
        System.assertEquals(37, total.CurrencyCode);
        System.assertEquals(OmnibeesData.CHARGE_TYPE_PER_STAY, total.ChargeType);

        List<OmnibeesData.GuaranteeAccepted> guaranteesAccepted = requisicao.HotelReservationsType.HotelReservations[0].ResGlobalInfo.Guarantee.GuaranteesAcceptedType.GuaranteesAccepted;

        System.assertEquals(1, guaranteesAccepted.size());

        OmnibeesData.GuaranteeAccepted guaranteeAccepted = requisicao.HotelReservationsType.HotelReservations[0].ResGlobalInfo.Guarantee.GuaranteesAcceptedType.GuaranteesAccepted[0];

        System.assertEquals(OmnibeesData.GUARANTEE_TYPE_CODE_VOUCHER, guaranteeAccepted.GuaranteeTypeCode);

        OmnibeesData.ResStatus resStatus = requisicao.HotelReservationsType.HotelReservations[0].ResStatus;

        System.assertEquals(OmnibeesData.TRANSACTION_ACTION_TYPE_BOOK, resStatus.TransactionActionType);

        List<OmnibeesData.ResGuest> resGuests = requisicao.HotelReservationsType.HotelReservations[0].ResGuestsType.ResGuests;

        System.assertEquals(4, resGuests.size());

        System.assertEquals(1, resGuests[0].ResGuestRPH);
        System.assertEquals(null, resGuests[0].Age);
        System.assertEquals('João da Silva', resGuests[0].Profiles.ProfileInfos[0].Profile.Customer.PersonName.GivenName);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_ADULT, resGuests[0].AgeQualifyingCode);

        System.assertEquals(2, resGuests[1].ResGuestRPH);
        System.assertEquals(null, resGuests[1].Age);
        System.assertEquals('Maria da Silva', resGuests[1].Profiles.ProfileInfos[0].Profile.Customer.PersonName.GivenName);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_ADULT, resGuests[1].AgeQualifyingCode);

        System.assertEquals(3, resGuests[2].ResGuestRPH);
        System.assertEquals(10, resGuests[2].Age);
        System.assertEquals('Guilherme da Silva', resGuests[2].Profiles.ProfileInfos[0].Profile.Customer.PersonName.GivenName);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_CHILD, resGuests[2].AgeQualifyingCode);

        System.assertEquals(4, resGuests[3].ResGuestRPH);
        System.assertEquals(12, resGuests[3].Age);
        System.assertEquals('Ana da Silva', resGuests[3].Profiles.ProfileInfos[0].Profile.Customer.PersonName.GivenName);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_CHILD, resGuests[3].AgeQualifyingCode);

        List<OmnibeesData.RoomStay> roomStays = requisicao.HotelReservationsType.HotelReservations[0].RoomStaysType.RoomStays;

        System.assertEquals(1, roomStays.size());

        System.assertEquals(1001, roomStays[0].BasicPropertyInfo.HotelRef.HotelCode);

        List<OmnibeesData.GuestCount> guestCounts = roomStays[0].GuestCountsType.GuestCounts;

        System.assertEquals(3, guestCounts.size());

        System.assertEquals(2, guestCounts[0].Count);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_ADULT, guestCounts[0].AgeQualifyCode);
        System.assertEquals(new List<Integer> { 1, 2 }, guestCounts[0].ResGuestRPH);

        System.assertEquals(1, guestCounts[1].Count);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_CHILD, guestCounts[1].AgeQualifyCode);
        System.assertEquals(new List<Integer> { 3 }, guestCounts[1].ResGuestRPH);

        System.assertEquals(1, guestCounts[2].Count);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_CHILD, guestCounts[2].AgeQualifyCode);
        System.assertEquals(new List<Integer> { 4 }, guestCounts[2].ResGuestRPH);
    }

    @IsTest
    public static void deveEnviarRequisicao () {
        insert MarcarReservaOmnibeesCalloutFixtures.criarConfiguracaoCriarReservaDeHotelOmnibees();

        Test.setMock(HttpCalloutMock.class, MarcarReservaOmnibeesCalloutFixtures.criarMockDeSucesso());

        MarcarReservaOmnibeesCallout.Input entrada = new MarcarReservaOmnibeesCallout.Input();

        entrada.definirHospedesNomeadosDosQuartos(new List<HospedesNomeadosOmnibees>());
        entrada.definirQuartosParaReserva(new List<MarcarReservaOmnibeesCallout.QuartoParaReserva>());

        MarcarReservaOmnibeesCallout callout = new MarcarReservaOmnibeesCallout();

        Test.startTest();

        MarcarReservaOmnibeesCallout.MarcarReserveOmnibeesResponse resposta = callout.marcar(entrada);

        Test.stopTest();
        
        System.assertEquals('RES040664-1054', resposta.obterNumeroDaReserva());
    }
}