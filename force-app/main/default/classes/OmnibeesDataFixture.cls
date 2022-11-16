@IsTest
public class OmnibeesDataFixture {
    public static final Datetime CREATE_DATE_TIME = Datetime.now().addDays(5);
    public static final Datetime LAST_MODIFY_DATE_TIME = Datetime.now().addDays(8);
    
    public static OmnibeesData.Total criarTotal () {
        OmnibeesData.Total total = new OmnibeesData.Total();
        
        total.setAmountAfterTax(251.0);
        total.setAmountBeforeTax(79.0);
        total.setAmountIncludingMarkup(false);
        total.setAmountIsPackage(true);
        total.setChargeType(17);
        total.setCurrencyCode(37);
        
        return total;
    }
    
    public static OmnibeesData.GuaranteeAccepted criarGuaranteeAccepted () {
        OmnibeesData.GuaranteeAccepted guaranteeAccepted = new OmnibeesData.GuaranteeAccepted();
        
        guaranteeAccepted.setGuaranteeTypeCode(61);
        
        return guaranteeAccepted;
    }
    
    public static OmnibeesData.Guarantee criarGuarantee () {
        OmnibeesData.GuaranteesAcceptedType guaranteesAcceptedType = new OmnibeesData.guaranteesAcceptedType();
        
        guaranteesAcceptedType.setGuaranteesAccepted(new List<OmnibeesData.GuaranteeAccepted> {
            criarGuaranteeAccepted()
                });
        
        OmnibeesData.Guarantee guarantee = new OmnibeesData.Guarantee();
        
        guarantee.setGuaranteesAcceptedType(guaranteesAcceptedType);
        
        return guarantee;
    }
    
    public static OmnibeesData.ResGlobalInfo criarResGlobalInfo () {
        OmnibeesData.ResGlobalInfo resGlobalInfo = new OmnibeesData.ResGlobalInfo();
        
        resGlobalInfo.setTotal(criarTotal());
        resGlobalInfo.setGuarantee(criarGuarantee());
        
        return resGlobalInfo;
    }
    
    public static OmnibeesData.ProfileInfo criarProfileInfo () {
        OmnibeesData.PersonName personName = new OmnibeesData.PersonName();
        
        personName.setGivenName('Robert C. Martin');
        
        OmnibeesData.Customer customer = new OmnibeesData.Customer();
        
        customer.setPersonName(personName);
        
        OmnibeesData.Profile profile = new OmnibeesData.Profile();
        
        profile.setCustomer(customer);
        
        OmnibeesData.ProfileInfo profileInfo = new OmnibeesData.ProfileInfo();
        
        profileInfo.setProfile(profile);
        
        return profileInfo;
    }
    
    public static OmnibeesData.Profiles criarProfiles () {
        OmnibeesData.ProfileInfo profileInfo = criarProfileInfo();
        
        OmnibeesData.Profiles profiles = new OmnibeesData.Profiles();
        
        profiles.setProfileInfos(new List<OmnibeesData.ProfileInfo> {
            profileInfo
                });
        
        return profiles;
    }
    
    public static OmnibeesData.ResGuest criarResGuest () {
        OmnibeesData.ResGuest resGuest = new OmnibeesData.ResGuest();
        
        resGuest.setAge(17);
        resGuest.setResGuestRPH(3);
        resGuest.setPrimaryIndicator(false);
        resGuest.setAgeQualifyingCode(OmnibeesData.AGE_QUALIFY_CODE_CHILD);
        resGuest.setProfiles(criarProfiles());
        
        return resGuest;
    }
    
    public static OmnibeesData.ResGuestsType criarResGuestsType () {
        OmnibeesData.ResGuest resGuest = criarResGuest();
        
        OmnibeesData.ResGuestsType resGuestsType = new OmnibeesData.ResGuestsType();
        
        resGuestsType.setResGuests(new List<OmnibeesData.ResGuest> {
            resGuest
                });
        
        return resGuestsType;
    }
    
    public static OmnibeesData.RoomType criarRoomType () {
        OmnibeesData.RoomType roomType = new OmnibeesData.RoomType();
        
        return roomType;
    }
    
    public static OmnibeesData.RoomRate criarRoomRate () {
        OmnibeesData.RoomRate roomRate = new OmnibeesData.RoomRate();
        roomRate.EffectiveDate = DateTime.newInstance(2022, 1, 31, 14, 0, 0);
        roomRate.ExpireDate = DateTime.newInstance(2022, 1, 31, 14, 0, 0);
        roomRate.RoomId = 50;
        roomRate.RatePlanID = 40;
        roomRate.setTotal(criarTotal());
        
        return roomRate;
    }
    
    public static OmnibeesData.RatePlan criarRatePlan () {
        OmnibeesData.RatePlan ratePlan = new OmnibeesData.RatePlan();
        
        ratePlan.PaymentPolicies = criarPaymentPolicies();
        
        return ratePlan;
    }
    
    public static OmnibeesData.GuestCount criarGuestCount () {
        OmnibeesData.GuestCount guestCount = new OmnibeesData.GuestCount();
        
        guestCount.setCount(1);
        guestCount.setAgeQualifyCode(OmnibeesData.AGE_QUALIFY_CODE_CHILD);
        guestCount.setResGuestRPH(new List<Integer> { 1 });
        
        return guestCount;
    }
    
    public static OmnibeesData.GuestCountsType criarGuestCountsType () {
        OmnibeesData.GuestCountsType guestCountsType = new OmnibeesData.GuestCountsType();
        
        guestCountsType.setGuestCounts(new List<OmnibeesData.GuestCount> {
            criarGuestCount()
                });
        
        return guestCountsType;
    }
    
    public static OmnibeesData.BasicPropertyInfo criarBasicPropertyInfo () {
        OmnibeesData.BasicPropertyInfo basicPropertyInfo = new OmnibeesData.BasicPropertyInfo();
        basicPropertyInfo.ImageURL = 'www.imgurl.com';
        basicPropertyInfo.Address = criarAddress();
        basicPropertyInfo.Position = criarPosition();
        basicPropertyInfo.setHotelRef(criarHotelRef());
        
        return basicPropertyInfo;
    }
    
    public static OmnibeesData.HotelRef criarHotelRef () {
        OmnibeesData.HotelRef hotelRef = new OmnibeesData.HotelRef();
        
        hotelRef.setHotelCode(31);
        
        return hotelRef;
    }
    
    public static OmnibeesData.RoomStay criarRoomStay () {
        OmnibeesData.RoomStay roomStay = new OmnibeesData.RoomStay();
        
        roomStay.setIndexNumber('RES040821-1054/3');
        
        roomStay.setTotal(criarTotal());
        roomStay.setGuestCountsType(criarGuestCountsType());
        roomStay.setBasicPropertyInfo(criarBasicPropertyInfo());
        
        roomStay.setRoomTypes(new List<OmnibeesData.RoomType> {
            criarRoomType()
                });
        
        roomStay.setRoomRates(new List<OmnibeesData.RoomRate> {
            criarRoomRate()
                });
        
        roomStay.setRatePlans(new List<OmnibeesData.RatePlan> {
            criarRatePlan()
                });
        
        return roomStay;
    }
    
    public static OmnibeesData.RoomStaysType criarRoomStaysType () {
        OmnibeesData.RoomStay roomStay = criarRoomStay();
        
        OmnibeesData.RoomStaysType roomStaysType = new OmnibeesData.RoomStaysType();
        
        roomStaysType.setRoomStays(new List<OmnibeesData.RoomStay> {
            roomStay
                });
        
        return roomStaysType;
    }
    
    public static OmnibeesData.ResStatus criarResStatus () {
        OmnibeesData.ResStatus resStatus = new OmnibeesData.ResStatus();
        
        resStatus.setTransactionActionType(OmnibeesData.TRANSACTION_ACTION_TYPE_BOOK);
        
        return resStatus;
    }
    
    public static OmnibeesData.HotelReservation criarHotelReservation () {
        OmnibeesData.HotelReservation hotelReservation = new OmnibeesData.HotelReservation();
        
        hotelReservation.setCreateDateTime(CREATE_DATE_TIME);
        hotelReservation.setLastModifyDateTime(LAST_MODIFY_DATE_TIME);
        hotelReservation.setResGlobalInfo(criarResGlobalInfo());
        hotelReservation.setResGuestsType(criarResGuestsType());
        hotelReservation.setRoomStaysType(criarRoomStaysType());
        hotelReservation.setResStatus(criarResStatus());
        
        return hotelReservation;
    }
    
    public static OmnibeesData.HotelReservationsType criarHotelReservationsType () {
        OmnibeesData.HotelReservationsType hotelReservationsType = new OmnibeesData.HotelReservationsType();
        
        hotelReservationsType.setHotelReservations(new List<OmnibeesData.HotelReservation> {
            criarHotelReservation()
                });
        
        return hotelReservationsType;
    }
    
    public static OmnibeesData.StayDateRange criarStayDateRange (DateTime Start, DateTime End_x) {
        OmnibeesData.StayDateRange stayDateRange = new OmnibeesData.StayDateRange();
        
        stayDateRange.Start = Start;
        stayDateRange.End_x = End_x;
        
        return stayDateRange;
    }
    
    public static OmnibeesData.RoomStayCandidate criarRoomStayCandidate() {
        OmnibeesData.GuestCountsType gct = criarGuestCountsType();
        OmnibeesData.RoomStayCandidate rsc = new OmnibeesData.RoomStayCandidate();
        rsc.GuestCountsType = gct;
        rsc.Quantity = 1;
        rsc.RPH = 1;
        return rsc;
    }
    
    public static OmnibeesData.RoomStayCandidatesType criarRoomStayCandidateType() {
        OmnibeesData.RoomStayCandidatesType rsct = new OmnibeesData.RoomStayCandidatesType();
        rsct.RoomStayCandidates = new List<OmnibeesData.RoomStayCandidate>{criarRoomStayCandidate()};
            return rsct;
    }
    
    public static OmnibeesData.RoomDescription criarRoomDescription() {
        OmnibeesData.RoomDescription rd = new OmnibeesData.RoomDescription();
        rd.Language = 1;
        rd.Description = 'Descrição';
        
        return rd;
    }
    
    public static OmnibeesData.Address criarAddress() {
        OmnibeesData.Address add = new OmnibeesData.Address();    
        add.CountryCode = 10;
        add.StateProvCode = 10;
        add.CityCode = 10;
        add.AddressLine = 'adress line';
        add.CityName = 'city name';
        add.StateProv = 'state prov';
        add.CountryName = 'country name';
        add.ZoneCode = 10;
        add.ZoneName = 'zone name';
        return add;
    }
    
    public static OmnibeesData.AcceptedPayment criarAcceptedPayment() {
        OmnibeesData.AcceptedPayment ap = new OmnibeesData.AcceptedPayment();    
        ap.GuaranteeTypeCode = 3;
        ap.RPH = 1;
        return ap;
    }
    
    public static OmnibeesData.PaymentPolicies criarPaymentPolicies() {
        OmnibeesData.PaymentPolicies pp = new OmnibeesData.PaymentPolicies();    
        pp.AcceptedPayments = new List<OmnibeesData.AcceptedPayment>{criarAcceptedPayment()};
            return pp;
    }
    
    public static OmnibeesData.Position criarPosition() {
        OmnibeesData.Position position = new OmnibeesData.Position();
        position.Latitude = '11112254';
        position.Longitude = '11112235';
        return position;
    }
    
    public static OmnibeesData.Warning criarWarning() {
        OmnibeesData.Warning warning = new OmnibeesData.Warning();
        
        warning.ShortText = 'Texto curto';
        
        return warning;
    }
    
    public static OmnibeesData.WarningsType criarWarningsType() {
        OmnibeesData.WarningsType wt = new OmnibeesData.WarningsType();
        
        wt.Warnings = new List<OmnibeesData.Warning>{criarWarning()};
            
            return wt;
    }
    
    public static OmnibeesData.Error criarError() {
        OmnibeesData.Error error = new OmnibeesData.Error();
        
        error.ShortText = 'Texto curto';
        
        return error;
    }
    
    public static OmnibeesData.ErrorsType criarErrorsType() {
        OmnibeesData.ErrorsType et = new OmnibeesData.ErrorsType();
        
        et.Errors = new List<OmnibeesData.Error>{criarError()};
            
            return et;
    }
    
    public static OmnibeesData.UniqueID criarUniqueID() {
        OmnibeesData.UniqueID uid = new OmnibeesData.UniqueID();
        
        uid.setID('1234');
        uid.setType(2);
        
        return uid;
    }
    
    public static OmnibeesData.HotelResModify criarHotelResModify() {
        OmnibeesData.HotelResModify hrm = new OmnibeesData.HotelResModify();
        
        hrm.setResGuestsType(criarResGuestsType());
        hrm.setRoomStaysType(criarRoomStaysType());
        hrm.setResGlobalInfo(criarResGlobalInfo());
        hrm.setUniqueID(criarUniqueID());
        hrm.getAmountAfterTax();
        
        return hrm;
    }
    
    public static OmnibeesData.HotelResModifiesType criarHotelResModifiesType() {
        OmnibeesData.HotelResModifiesType hrmt = new OmnibeesData.HotelResModifiesType();
        
        hrmt.setHotelResModifiesType(new List<OmnibeesData.HotelResModify>{criarHotelResModify()});
        
        return hrmt; 
    }
    
    public static OmnibeesData.PenaltyDescription criarPenaltyDescription() {
        OmnibeesData.PenaltyDescription penaltyDescription = new OmnibeesData.PenaltyDescription();
        
        penaltyDescription.Name = 'Nome';
        penaltyDescription.Language = 1;
        penaltyDescription.Description = 'Descrição';
        
        return penaltyDescription;
    }
    
    public static OmnibeesData.MealsIncluded criarMealsIncluded() {
        OmnibeesData.MealsIncluded melasIncluded = new OmnibeesData.MealsIncluded();
        
        melasIncluded.Breakfast = true;
        melasIncluded.Lunch = true;
        melasIncluded.Dinner = true;
        melasIncluded.MealPlanIndicator = true;
        melasIncluded.MealPlanCode = 1;
        melasIncluded.ID = 1324; 
        melasIncluded.Name = 'Nome';
        melasIncluded.Description = 'Descrição';
        melasIncluded.ServicePricingType = 1;
        
        return melasIncluded;
    }
    
    public static OmnibeesData.MealsIncluded criarMealsIncludedSomenteJantar() {
        OmnibeesData.MealsIncluded melasIncluded = criarMealsIncluded();
        
        melasIncluded.Breakfast = false;
        melasIncluded.Lunch = false;
        melasIncluded.Dinner = true;
        
        return melasIncluded;
    }
    
    public static OmnibeesData.CancelPenalty criarCancelPenalty() {
        OmnibeesData.CancelPenalty cancelPenalty = new OmnibeesData.CancelPenalty();
        
        cancelPenalty.NonRefundable = true;   
        cancelPenalty.DeadLine = criarDeadLine();
        cancelPenalty.AmountPercent = criarAmountPercent();
        cancelPenalty.PenaltyDescription = criarPenaltyDescription();
        
        return cancelPenalty;
        
    }
    
    public static OmnibeesData.DeadLine criarDeadLine() {
        OmnibeesData.DeadLine deadLine = new OmnibeesData.DeadLine();
        deadLine.setAbsoluteDeadline(Date.today());
        deadLine.setOffsetUnitMultiplier(1);
        deadLine.TimeUnitType = 2;
        deadLine.OffsetDropTime = 3;
        
        return deadLine;
    }
    
    public static OmnibeesData.AmountPercent criarAmountPercent() {
        OmnibeesData.AmountPercent amountPercent = new OmnibeesData.AmountPercent();
        
        amountPercent.NmbrOfNights = 1;
        amountPercent.Amount = 2.0;
        amountPercent.Percent = 3.0;
        amountPercent.CurrencyCode = 4;
        
        return amountPercent;
    }
}