@IsTest
public class OmnibeesDataTest {
   
    @IsTest
    public static void deveCriarGuaranteeComDadosValidos () {
        OmnibeesData.Guarantee guarantee = OmnibeesDataFixture.criarGuarantee();

        System.assertEquals(1, guarantee.GuaranteesAcceptedType.GuaranteesAccepted.size());
    }

    @IsTest
    public static void deveCriarGuaranteeAcceptedComDadosValidos () {
        OmnibeesData.GuaranteeAccepted guaranteeAccepted = OmnibeesDataFixture.criarGuaranteeAccepted();

        System.assertEquals(61, guaranteeAccepted.GuaranteeTypeCode);
    }

    @IsTest
    public static void deveCriarResGuestsTypeComDadosValidos () {
        OmnibeesData.ResGuestsType resGuestsType = OmnibeesDataFixture.criarResGuestsType();

        System.assertEquals(1, resGuestsType.ResGuests.size());
    }

    @IsTest
    public static void deveCriarResGuestComDadosValidos () {
        OmnibeesData.ResGuest resGuest = OmnibeesDataFixture.criarResGuest();

        System.assertEquals('Robert C. Martin', resGuest.obterNomeDoHospede());
        System.assertEquals(17, resGuest.Age);
        System.assertEquals(3, resGuest.ResGuestRPH);
        System.assertEquals(false, resGuest.getPrimaryIndicator());
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_CHILD, resGuest.AgeQualifyingCode);
        System.assertNotEquals(null, resGuest.Profiles);
    }

    @IsTest
    public static void deveCriarProfilesComDadosValidos () {
        OmnibeesData.Profiles profiles = OmnibeesDataFixture.criarProfiles();

        System.assertEquals(1, profiles.ProfileInfos.size());
    }

    @IsTest
    public static void deveCriarProfileInfoComDadosValidos () {
        OmnibeesData.ProfileInfo profileInfo = OmnibeesDataFixture.criarProfileInfo();

        System.assertEquals('Robert C. Martin', profileInfo.Profile.Customer.PersonName.GivenName);
    }

    @IsTest
    public static void deveCriarRoomStayComDadosValidos () {
        OmnibeesData.RoomStay roomStay = OmnibeesDataFixture.criarRoomStay();

        System.assertEquals('RES040821-1054/3', roomStay.IndexNumber);
        
        System.assertNotEquals(null, roomStay.BasicPropertyInfo);
        System.assertNotEquals(null, roomStay.GuestCountsType);
        System.assertNotEquals(null, roomStay.Total);

        System.assertEquals(1, roomStay.RatePlans.size());
        System.assertEquals(1, roomStay.RoomTypes.size());
        System.assertEquals(1, roomStay.RoomRates.size());
    }

    @IsTest
    public static void deveCriarBasicPropertyInfoComDadosValidos () {
        OmnibeesData.BasicPropertyInfo basicPropertyInfo = OmnibeesDataFixture.criarBasicPropertyInfo();

        System.assertNotEquals(null, basicPropertyInfo.HotelRef);
    }

    @IsTest
    public static void deveCriarHotelRefComDadosValidos () {
        OmnibeesData.HotelRef hotelRef = OmnibeesDataFixture.criarHotelRef();

        System.assertEquals(31, hotelRef.HotelCode);
    }

    @IsTest
    public static void deveCriarGuestCountsTypeComDadosValidos () {
        OmnibeesData.GuestCountsType guestCountsType = OmnibeesDataFixture.criarGuestCountsType();

        System.assertEquals(1, guestCountsType.GuestCounts.size());
    }

    @IsTest
    public static void deveCriarGuestCountComDadosValidos () {
        OmnibeesData.GuestCount guestCount = OmnibeesDataFixture.criarGuestCount();

        List<Integer> expectedResGuestRPH = new List<Integer> { 1 };

        System.assertEquals(1, guestCount.Count);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_CHILD, guestCount.AgeQualifyCode);

        System.assertEquals(expectedResGuestRPH, guestCount.ResGuestRPH);
    }

    @IsTest
    public static void deveCriarRoomTypeComDadosValidos () {
        OmnibeesData.RoomType roomType = OmnibeesDataFixture.criarRoomType();
    }

    @IsTest
    public static void deveCriarRoomRateComDadosValidos () {
        OmnibeesData.RoomRate roomRate = OmnibeesDataFixture.criarRoomRate();
		roomRate.Total.CurrencyCode = 16;
        System.assertNotEquals(null, roomRate.getTotal());

        System.assertEquals(79.0, roomRate.getTotalBeforeTax());
        System.assertEquals(251.0, roomRate.getTotalAfterTax());
        System.assertEquals(50, roomRate.obterRoomID());
        System.assertEquals(40, roomRate.obterRatePlanId());
        System.assert(null == roomRate.anularServiceRPHsParaEfetuarReserva());
        System.assertEquals(true, roomRate.aceitaPagamentoEmReal());
        System.assertEquals(false, roomRate.aceitaPagamentoEmEuro());
        System.assertEquals(false, roomRate.aceitaPagamentoEmDolar());

    }

    @IsTest
    public static void deveCriarRatePlanComDadosValidos () {
        OmnibeesData.RatePlan ratePlan = OmnibeesDataFixture.criarRatePlan();
		ratePlan.EffectiveDate = System.today();
        ratePlan.CurrencyCode = 16;
        
        ratePlan.CancelPenalties = new List<OmnibeesData.CancelPenalty> {OmnibeesDataFixture.criarCancelPenalty()};
        ratePlan.MealsIncluded = OmnibeesDataFixture.criarMealsIncluded();

        ratePlan.RatePlanId = 1;

        System.assert(ratePlan.obterMealsIncluded() != null);
        System.assert(ratePlan.obterPoliticaDeCancelamento() != null);
        System.assert(ratePlan.obterPoliticasDeCancelamento() != null);
        System.assertEquals(1, ratePlan.obterRatePlanId());
        System.assertEquals(1, ratePlan.obterMealPlanCode());
        System.assertEquals(true, ratePlan.almocoIncluso());
        System.assertEquals(true, ratePlan.jantaIncluso());
        System.assert(ratePlan.obterDataDeCheckIn() != null);
        System.assertEquals(true, ratePlan.aceitaPagamentoEmReal());
        System.assertEquals(false, ratePlan.aceitaPagamentoEmEuro());
        System.assertEquals(false, ratePlan.aceitaPagamentoEmDolar());
        System.assertEquals(16, ratePlan.obterCurrencyCode());
        System.assertEquals(true,ratePlan.aceitaPagamentoEmVoucher());
    }

    @IsTest
     public static void deveCriarRatePlanComRegimeDeAlimentacaoRefeicaoNaoInclusaValido () {
        OmnibeesData.RatePlan ratePlan = OmnibeesDataFixture.criarRatePlan();

        System.assertEquals('Refeição  não inclusa', ratePlan.obterRegimeDeAlimentacao());
     }

     @IsTest
     public static void deveCriarRatePlanComRegimeDeAlimentacaoAllInclusiveValido () {
        OmnibeesData.RatePlan ratePlan = OmnibeesDataFixture.criarRatePlan();

        ratePlan.setMealsIncluded(OmnibeesDataFixture.criarMealsIncluded());

        ratePlan.MealsIncluded.MealPlanCode = 1;
        System.assertEquals('All inclusive', ratePlan.obterRegimeDeAlimentacao());
     }

     @IsTest
     public static void deveCriarRatePlanComRegimeDeAlimentacaoPensaoCompletaValido () {
        OmnibeesData.RatePlan ratePlan = OmnibeesDataFixture.criarRatePlan();

        ratePlan.setMealsIncluded(OmnibeesDataFixture.criarMealsIncluded());

        ratePlan.MealsIncluded.MealPlanCode = 10;
        System.assertEquals('Pensão Completa', ratePlan.obterRegimeDeAlimentacao());
     }

     @IsTest
     public static void deveCriarRatePlanComRegimeDeAlimentacaoCafeDaManhaValido () {
        OmnibeesData.RatePlan ratePlan = OmnibeesDataFixture.criarRatePlan();

        ratePlan.setMealsIncluded(OmnibeesDataFixture.criarMealsIncluded());

        ratePlan.MealsIncluded.MealPlanCode = 3;
        ratePlan.MealsIncluded.dinner = false;
        ratePlan.MealsIncluded.lunch = false;
        System.assertEquals('Café da manhã', ratePlan.obterRegimeDeAlimentacao());
     }

     @IsTest
     public static void deveCriarRatePlanComRegimeDeAlimentacaoAlmocoValido () {
        OmnibeesData.RatePlan ratePlan = OmnibeesDataFixture.criarRatePlan();

        ratePlan.setMealsIncluded(OmnibeesDataFixture.criarMealsIncluded());
  
        ratePlan.MealsIncluded.MealPlanCode = 12;
        ratePlan.MealsIncluded.dinner = false;
        ratePlan.MealsIncluded.lunch = true;
        System.assertEquals('Meia pensão - almoço', ratePlan.obterRegimeDeAlimentacao());
     }

     @IsTest
     public static void deveCriarRatePlanComRegimeDeAlimentacaoJantarValido () {
        OmnibeesData.RatePlan ratePlan = OmnibeesDataFixture.criarRatePlan();

        ratePlan.setMealsIncluded(OmnibeesDataFixture.criarMealsIncludedSomenteJantar());

        ratePlan.MealsIncluded.MealPlanCode = 12;
        ratePlan.MealsIncluded.dinner = true;
        ratePlan.MealsIncluded.lunch = false;
        System.assertEquals('Meia pensão - jantar', ratePlan.obterRegimeDeAlimentacao());
     }

    @IsTest
    public static void deveCriarResStatusComDadosValidos () {
        OmnibeesData.ResStatus resStatus = OmnibeesDataFixture.criarResStatus();

        System.assertEquals(OmnibeesData.TRANSACTION_ACTION_TYPE_BOOK, resStatus.TransactionActionType);
    }

	@isTest
    public static void deveCriarStayDateRangeComDadosValidos () {
        DateTime Start = System.now();
        DateTime End_x = System.now().addDays(3);

        OmnibeesData.StayDateRange stayDate = OmnibeesDataFixture.criarStayDateRange(Start, End_x);

        System.assertEquals(Start, stayDate.Start);
        System.assertEquals(End_x, stayDate.End_x);
    }
    
    @isTest
    public static void deveCriarRoomStayCandidatesType() {      
      	OmnibeesData.RoomStayCandidatesType rsct = OmnibeesDataFixture.criarRoomStayCandidateType();
 
        System.assertEquals(1, rsct.RoomStayCandidates.size());
    }
    
    @isTest
    public static void deveCriarRoomStayCandidate() {
        OmnibeesData.RoomStayCandidate rsc = OmnibeesDataFixture.criarRoomStayCandidate();

        System.assertEquals(1, rsc.obterGuestCountsType().GuestCounts.get(0).Count);
        System.assertEquals(OmnibeesData.AGE_QUALIFY_CODE_CHILD, rsc.obterGuestCountsType().GuestCounts.get(0).AgeQualifyCode);
        System.assertEquals(1, rsc.Quantity);
        System.assertEquals(1, rsc.RPH);
    }
    
    @isTest
    public static void DeveCriarRoomStaysType() {
        OmnibeesData.RoomStaysType rst = new OmnibeesData.RoomStaysType();
        rst.MoreIndicator = true;
        rst.setRoomStays(new List<OmnibeesData.RoomStay>{OmnibeesDataFixture.criarRoomStay()});
        
        System.assertEquals(rst.RoomStays[0],rst.obterDetalhesDaReserva());
        System.assertEquals(251.0,rst.getAmountAfterTax());
        System.assertEquals(251.0,rst.obterValorAposTaxas());
    }

    @isTest
    public static void DeveCriarRoomType() {
        OmnibeesData.RoomType rt = new OmnibeesData.RoomType();

        rt.RoomID = 1234;
        rt.RoomName = 'Quarto 1';
        rt.MaxOccupancy = 5;
        rt.RoomDescription = OmnibeesDataFixture.criarRoomDescription();

        System.assertEquals(1234, rt.obterRoomID());
        System.assertEquals('Quarto 1', rt.obterRoomName());
        System.assertEquals(5, rt.obterMaxOccupancy());  
        System.assertEquals('Descrição', rt.obterDescription()); 
        System.assert(rt.obterRoomDescription()!=null);
    }
    
    @isTest
    public static void deveCriarRoomDescription() {
        OmnibeesData.RoomDescription rd = OmnibeesDataFixture.criarRoomDescription();

        System.assertEquals('Descrição', rd.obterDescription());
    }
    
    @isTest
    public static void deveCriarRoomStay() {
        OmnibeesData.RoomStay rs = OmnibeesDataFixture.criarRoomStay();

        System.assertEquals(1, rs.obterRoomTypes().size());
        System.assertEquals(1, rs.obterRoomRates().size());
        System.assertEquals(1, rs.obterRatePlans().size());
        System.assertEquals(true, rs.aceitaVoucher());
        System.assertEquals('www.imgurl.com', rs.obterUrlDaImagemDoHotel());
        System.assertEquals('adress line', rs.obterEnderecoDoHotel());
        System.assertEquals(31, rs.obterCodigoDoHotel());
        System.assertEquals(1, rs.obterRoomID().size());
        System.assertEquals(1, rs.obterAmountAfterTax().size());
        System.assertEquals('11112254', rs.obterLatitudeDoHotel());
        System.assertEquals('11112235', rs.obterLongitudeDoHotel());
        System.assertEquals(1, rs.obterCurrencyCode().size());
        System.assertEquals(1, rs.obterRatePlanId().size());
        System.assertEquals(1, rs.obterFormasDePagamentos().size());
        System.assertEquals(251.0, rs.getAmountAfterTax());
        System.assertEquals(251.0, rs.obterValorAposTaxas());
        System.assertEquals(DateTime.newInstance(2022, 1, 31, 14, 0, 0), rs.obterDataDeCheckIn());
        System.assertEquals(DateTime.newInstance(2022, 1, 31, 14, 0, 0), rs.obterDataDeCheckOut());
        System.assert(rs.obterRoomRatesComMenorTarifa() != null);
        System.assertEquals(10, rs.obterCodigoPais());
    }
    
    @isTest
    public static void deveCriarWarningsType() {
        OmnibeesData.WarningsType wt = OmnibeesDataFixture.criarWarningsType();
 
        System.assertEquals(1, wt.Warnings.size());
    }

    @isTest
    public static void deveCriarErrorsType() {
        OmnibeesData.ErrorsType et = OmnibeesDataFixture.criarErrorsType();

        System.assertEquals(1, et.Errors.size());
    }

    @isTest
    public static void deveCriarUniqueID(){
        OmnibeesData.UniqueID uid = OmnibeesDataFixture.criarUniqueID();

        System.assertEquals('1234', uid.obterID());
        System.assertEquals(2, uid.Type);
    }

    @isTest
    public static void deveCriarHotelResModify(){
        OmnibeesData.HotelResModify hrm = OmnibeesDataFixture.criarHotelResModify();
        
        System.assertEquals(251.0, hrm.getAmountAfterTax());      
    }

    @isTest
    public static void deveCriarHotelResModifiesType() {
        OmnibeesData.HotelResModifiesType hrmt = OmnibeesDataFixture.criarHotelResModifiesType();

        System.assertEquals(251.0, hrmt.getAmountAfterTax());
        System.assertEquals(15562.00, hrmt.getTotalAmountAfterTax());
    }

    @isTest
    public static void deveCriarCancelPenalty() {
        OmnibeesData.CancelPenalty cp = new OmnibeesData.CancelPenalty();
		cp.NonRefundable = true;
        cp.PenaltyDescription = OmnibeesDataFixture.criarPenaltyDescription();
		
        System.assertEquals('Descrição', cp.obterDescription());
        System.assertEquals(true, cp.isNonRefundable());
        System.assert(cp.obterDeadline() == null);
        System.assert(cp.obterPenaltyDescription() != null);
        cp.setNonRefundable(false);
        System.assertEquals(false, cp.isNonRefundable());
    }
    
    @isTest
    static void deveCriarPenaltyDescription() {
        OmnibeesData.PenaltyDescription pd = new OmnibeesData.PenaltyDescription();
        pd.setDescription('Oi, eu sou o Goku');
        
        System.assertEquals('Oi, eu sou o Goku',pd.obterDescription());
    }
    
    @isTest
    static void deveCriarHotelReservationsType() {
        OmnibeesData.HotelReservationsType hr = OmnibeesDataFixture.criarHotelReservationsType();
        hr.ResGuestsType = OmnibeesDataFixture.criarResGuestsType();
        System.assert(hr.obterDetalhesDaReserva() !=null);
        System.assertEquals(251.0, hr.obterValorAposTaxas());
        System.assert(hr.obterRoomStaysType() !=null);
        System.assert(hr.obterHospedesNomeados().size() != null);
    }
    
    @isTest
    static void deveCriarHotelReservation() {
        OmnibeesData.HotelReservation hr = OmnibeesDataFixture.criarHotelReservation();
        hr.setDefaultPOS();
        System.assert(hr.POS != null);
    }
    
    @isTest
    static void deveCriarDeadLine() {
        OmnibeesData.DeadLine dl = OmnibeesDataFixture.criarDeadLine();
        System.assert(dl.obterAbsoluteDeadline() != null);
        System.assert(dl.dataLimiteCancelamento() != null);
        System.assertEquals(1, dl.obterOffsetUnitMultiplier());
        System.assertEquals(1, dl.limiteDiasParaCancelamentoAntesCheckin());
        System.assertEquals(true, dl.possuiDataLimiteCancelamento());
		System.assertEquals(true, dl.possuiLimiteDiasParaCancelamentoAntesCheckin());
    }
    
    static void deveCriarResGlobalInfo() {
        OmnibeesData.ResGlobalInfo rg = OmnibeesDataFixture.criarResGlobalInfo();
        OmnibeesData.CommentsType ct = new  OmnibeesData.CommentsType();
        OmnibeesData.Comment com = new OmnibeesData.Comment('Teste');
        rg.setCommentsType(ct);
    }
     
    static void deveCriarCommentsType() {
        OmnibeesData.CommentsType ct = new  OmnibeesData.CommentsType();
        OmnibeesData.Comment com = new OmnibeesData.Comment('Teste');
        ct.setComments(new List<OmnibeesData.Comment>{com});
    }
    
    static void deveCriarHotelReservationsIDsType() {
        OmnibeesData.HotelReservationsIDsType hr = new  OmnibeesData.HotelReservationsIDsType();
        OmnibeesData.HotelReservationID hid = new OmnibeesData.HotelReservationID('Teste');
        
        hr.setHotelReservationIDs(new List<OmnibeesData.HotelReservationID>{hid});
    }
    
   

}