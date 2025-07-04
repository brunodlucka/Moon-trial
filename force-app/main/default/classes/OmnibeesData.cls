public class OmnibeesData {
    public static Integer PMS_RES_STATUS_TYPE_RESERVED = 1;

    public static Integer GUARANTEE_TYPE_CODE_VOUCHER = 3;

    public static Integer CURRENCY_CODE_USD = 109;
    public static Integer CURRENCY_CODE_BRL = 16;
    public static Integer CURRENCY_CODE_EUR = 34;

    public static Integer CHARGE_TYPE_PER_STAY = 12;

    public static Integer AGE_QUALIFY_CODE_CHILD = 8;
    public static Integer AGE_QUALIFY_CODE_ADULT = 10;

    public static Integer TRANSACTION_ACTION_TYPE_BOOK = 1;

    public static Integer TYPE_RESERVATION = 14;

    public class Address {
        public Integer CountryCode;
        public Integer StateProvCode;
        public Integer CityCode;
        public String AddressLine;
        public String CityName;
        public String StateProv;
        public String CountryName;
        public Integer ZoneCode;
        public String ZoneName;
    }

    public class StayDateRange {
        public DateTime Start { get; set; }
        public DateTime End_x { get; set; }
    }

    public class RoomStayCandidatesType {
        public List<RoomStayCandidate> RoomStayCandidates { get; set; }
    }

    public class RoomStayCandidate {
        public GuestCountsType GuestCountsType { get; set; }
        public Integer Quantity { get; set; }
        public Integer RPH { get; set; }

        public GuestCountsType obterGuestCountsType () {
            return this.GuestCountsType;
        }
    }

    public class GuestCountsType {
        public List<GuestCount> GuestCounts { get; set; }

        public void setGuestCounts (List<GuestCount> guestCounts) {
            this.GuestCounts = guestCounts;
        }
    }

    public class GuestCount {
        public Integer AgeQualifyCode { get; set; }
        public Integer Count { get; set; }
        public Integer Age { get; set; }
        public List<Integer> ResGuestRPH;

        public void setAgeQualifyCode (Integer ageQualifyCode) {
            this.AgeQualifyCode = ageQualifyCode;
        }

        public void setCount (Integer count) {
            this.Count = count;
        }

        public void setAge (Integer age) {
            this.Age = age;
        }        

        public void setResGuestRPH (List<Integer> resGuestRPH) {
            this.ResGuestRPH = resGuestRPH;
        }
    }

    public class RoomStaysType {
        public Boolean MoreIndicator;
        public List<RoomStay> RoomStays;

        public void setRoomStays (List<RoomStay> roomStay) {
            this.RoomStays = roomStay;
        }

        public Decimal getAmountAfterTax () {
            return this.RoomStays[0].getAmountAfterTax();
        }

        public RoomStay obterDetalhesDaReserva() {
            return this.RoomStays[0];
        }

        public Decimal obterValorAposTaxas() {
            return this.RoomStays[0].obterValorAposTaxas();
        }

        public String obterIndexNumber() {
            return this.IndexNumber;
        }

        // Teste Gabriel
        public List<OmnibeesData.RoomStay> obterRoomStays() {
            return this.RoomStays;
        }
    }

    public class RoomStay implements ObterDisponiblidadeHoteisOmnibeesUseCase.IEstadiaEmQuarto, CancelarReservaOmnibeesUseCase.IDetalhesDaReserva {
        public Integer RPH;
        public List<RoomType> RoomTypes;
        public List<RatePlan> RatePlans;
        public List<RoomRate> RoomRates;
        public Total Total;
        public GuestCountsType GuestCountsType;
        public BasicPropertyInfo BasicPropertyInfo;
        public String IndexNumber;
        public TPA_Extensions TPA_Extensions;

        public Integer RoomStayLanguage;

        public List<RoomType> obterRoomTypes(){
            return RoomTypes;
        }

        public List<RoomRate> obterRoomRates(){
            return RoomRates;
        }

        public List<RoomRate> obterRoomRatesComMenorTarifa(){

            Map<String, RoomRate> mapaDeRoomRates = new Map<String, RoomRate>();

            for(RoomRate roomRate : this.RoomRates) {
                if(mapaDeRoomRates.containsKey(roomRate.obterComposicaoRatePlamIdRoomId())){
                    RoomRate roomRateMapeado = mapaDeRoomRates.get(roomRate.obterComposicaoRatePlamIdRoomId());
                    if(roomRate.getTotalAfterTax() < roomRateMapeado.getTotalAfterTax()) {
                        mapaDeRoomRates.put(roomRate.obterComposicaoRatePlamIdRoomId(), roomRate);
                    }
                }else {
                    mapaDeRoomRates.put(roomRate.obterComposicaoRatePlamIdRoomId(), roomRate);
                }
            }
            
            return mapaDeRoomRates.values();
        }

        public List<RatePlan> obterRatePlans(){
            return RatePlans;
        }

        public void setRatePlans (List<RatePlan> ratePlans) {
            this.RatePlans = ratePlans;
        }

        public void setRoomRates (List<RoomRate> roomRates) {
            this.RoomRates = roomRates;
        }

        public void setRoomTypes (List<RoomType> roomTypes) {
            this.RoomTypes = roomTypes;
        }

        public void setGuestCountsType (GuestCountsType guestCountsType) {
            this.GuestCountsType = guestCountsType;
        }

        public void setBasicPropertyInfo (BasicPropertyInfo basicPropertyInfo) {
            this.BasicPropertyInfo = basicPropertyInfo;
        }

        public void setTotal (Total total) {
            this.Total = total;
        }

        public void setIndexNumber(String indexNumber) {
            this.IndexNumber = indexNumber;
        }

        public Boolean aceitaVoucher(){
            for(Integer formaDePagamento : obterFormasDePagamentos()){
                if(formaDePagamento == 3){
                    return true;
                }
            }
            return false;
        }

        public String obterUrlDaImagemDoHotel() {

            String URL = this.BasicPropertyInfo.ImageURL;
            String imagemParaIgnorar;
            String imagemParaSubstituir;

            if(URL == null) return URL;
            try {
                String codigoDoHotel = URL.substringafter('Images/');
                codigoDoHotel = codigoDoHotel.substringbefore('/Property');
                imagemParaIgnorar = ParametrosHotelaria__mdt.getInstance('Hotel'+ String.valueOf(codigoDoHotel))?.ImagemParaIgnorar__c;
                imagemParaSubstituir = ParametrosHotelaria__mdt.getInstance('Hotel'+ String.valueOf(codigoDoHotel))?.ImagemParaSubstituir__c;
            } catch (Exception ex) {}
            

            if(imagemParaIgnorar != null && imagemParaIgnorar == URL){
                return imagemParaSubstituir;
            }

            return URL;
        }

        public String obterEnderecoDoHotel() {
            return this.BasicPropertyInfo.Address.AddressLine;
        }

        public Integer obterCodigoDoHotel() {
            return this.BasicPropertyInfo.HotelRef.HotelCode;
        }

        public List<Integer> obterRoomID() {
            List<Integer> roomIdQuarto = new List<Integer>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate roomRate : RoomRates){
                roomIdQuarto.add(roomRate.obterRoomId());
            }

            return roomIdQuarto;
        }

        public List<Decimal> obterAmountAfterTax() {
            List<Decimal> valorAmountAfterTax = new List<Decimal>();
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate taxa : RoomRates ) {
                valorAmountAfterTax.add(taxa.getTotalAfterTax());
            }

            return valorAmountAfterTax;
        }

        public String obterLatitudeDoHotel() {
            return this.BasicPropertyInfo.Position.Latitude;
        }

        public String obterLongitudeDoHotel() {
            return this.BasicPropertyInfo.Position.Longitude;
        }

        public Integer obterCodigoPais() {
            return this.BasicPropertyInfo.Address.CountryCode;
        }

        public List<Integer> obterCurrencyCode() {
            List<Integer> valorCurrencyCode = new List<Integer>();
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate moedaCorrente : RoomRates ) {
                valorCurrencyCode.add(moedaCorrente.obterCurrencyCode());
            }

            return valorCurrencyCode;
        }

        public List<Integer> obterRatePlanId(){
            List<Integer> ratePlanIds = new List<Integer>();
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate roomRate : RoomRates){
                ratePlanIds.add(roomRate.obterRatePlanId());
            }
            return ratePlanIds;
        }

        public List<Integer> obterFormasDePagamentos(){
            List<Integer> formasDePagamento = new List<Integer>();

            for(OmnibeesData.RatePlan planoDeTarifa : RatePlans){
                List<Integer> formasDePagamentoDoPlanoDeTarifa = planoDeTarifa.obterFormasDePagamentos();

                formasDePagamento.addAll(formasDePagamentoDoPlanoDeTarifa);
            }

            return formasDePagamento;
        }

        public Decimal getAmountAfterTax () {
            return this.Total.getAmountAfterTax();
        }

        public DateTime obterDataDeCheckIn() {
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate roomRate : RoomRates) {
            	return roomRate.getEffectiveDate();
            }
            throw new GenericException('Lista de RoomRate vazia');
        }

        public DateTime obterDataDeCheckOut() {
            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate roomRate : RoomRates) {
                return roomRate.getExpireDate();
            }
            throw new GenericException('Lista de RoomRate vazia');
        }

        public Decimal obterValorAposTaxas() {
            return this.Total.getAmountAfterTax();
        }

        public Integer obterRating() {
            return this.BasicPropertyInfo?.Award?.Rating;
        }
    }

    public class RoomType implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomType {
        public Integer RoomID;
        public String RoomName;
        public RoomDescription RoomDescription;
        public List<Occupancy> Occupancies;
        public Integer NumberOfUnits;
        public Integer MaxOccupancy;

        public String obterDescription(){
            return RoomDescription.Description;
        }

        public Integer obterRoomID() {
            return this.RoomID;
        }

        public Integer obterMaxOccupancy() {
            return this.MaxOccupancy;
        }

        public String obterRoomName() {
            return this.RoomName;
        }

        public RoomDescription obterRoomDescription() {
            return this.RoomDescription;
        }

        public Integer obterNumberOfUnits() {
            return this.NumberOfUnits;
        }
    }

    public class Occupancy {
        public Integer MinOccupancy;
        public Integer MaxOccupancy;
        public Integer AgeQualifyingCode;
        public Integer MinAge;
        public Integer MaxAge;
    }
    
    public class RoomDescription implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomDescription {
        public Integer Language;
        public String Description;

        public String obterDescription() {
            return this.Description;
        }
    }

    public class RatePlan implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlan {
        public Datetime EffectiveDate;
        public Datetime ExpireDate;
        public String RatePlanName;
        public List<Guarantee> Guarantees;
        public List<CancelPenalty> CancelPenalties;
        public List<RatePlanInclusion> RatePlanInclusions;
        public MealsIncluded  MealsIncluded;
        public Integer RatePlanId;
        public RatePlanDescription RatePlanDescription;
        public List<Offer> Offers;
        public PaymentPolicies PaymentPolicies;
        public Comission Comission;
        public Integer CurrencyCode;
        public Integer RatePlanTypeCode;
        public Integer SortOrder;
        public Boolean PriceViewableInd;
        public TPA_Extensions TPA_Extensions;

        public void setMealsIncluded (MealsIncluded mealsIncluded) {
            this.MealsIncluded = mealsIncluded;
        }

        public MealsIncluded obterMealsIncluded() {
            return this.MealsIncluded;
        }

        public List<CancelPenalty> obterPoliticasDeCancelamento() {
            return this.CancelPenalties;
        }

        public Integer obterRatePlanId() {
            return this.RatePlanId;
        }

        public String obterPoliticaDeCancelamento(){
            String politicas;
            for(CancelPenalty politicaCancelamento : CancelPenalties){
                if(politicaCancelamento.PenaltyDescription != null){
                    politicas = politicaCancelamento.PenaltyDescription.Description;
                }
            }
            return politicas;
        }

        public String obterExtrasIncluidos() {
            List<String> extrasIncluidos = new List<String>();

            if (String.isNotEmpty(this.MealsIncluded?.Description)) {
                extrasIncluidos.add(concatenaPontoFinalNaDescricao(this.MealsIncluded.Description));
            }

            if (this.RatePlanInclusions != null) {
                for (RatePlanInclusion ratePlanInclusion : this.RatePlanInclusions) {
                    if (String.isNotEmpty(ratePlanInclusion.RatePlanInclusionDesciption?.obterDescription())) {
                        extrasIncluidos.add(concatenaPontoFinalNaDescricao(ratePlanInclusion.RatePlanInclusionDesciption.obterDescription()));
                    }
                }
            }

            if (extrasIncluidos.size() > 0) {
                extrasIncluidos.add(0, Label.txtExtrasIncluidosNaTarifaOmnibees);
                return String.join(extrasIncluidos, ' ');
            }

            return null;
        }

        public String concatenaPontoFinalNaDescricao(String descricao) {
            if (!descricao.endsWith('.')) {
                descricao += '.';
            }

            return descricao;
        }

        public String obterRegimeDeAlimentacao(){
            String regimeAlimentacao = '';
            
            if(MealsIncluded == null) {
               regimeAlimentacao = 'Refeição  não inclusa';
               return regimeAlimentacao;
            }
               
            List<RegimeAlimentacao__mdt> todosOsRegimes = RegimeAlimentacao__mdt.getAll().values();
            for(RegimeAlimentacao__mdt regime : todosOsRegimes){
                
                if(MealsIncluded.mealPlanCode == regime.mealPlanCode__c && 
                   MealsIncluded.lunch == regime.lunch__c && 
                   MealsIncluded.dinner == regime.dinner__c ) {
                    regimeAlimentacao = regime.MasterLabel;
                    break;
                }
            }
            return regimeAlimentacao.contains('Meia pensão') ? 'Meia pensão' : regimeAlimentacao;
        }

        public Integer obterMealPlanCode(){
            if(MealsIncluded == null){
                return 0;
            }
            else{
                return MealsIncluded.mealPlanCode;
            }
        }

        public Boolean almocoIncluso(){
            if(MealsIncluded == null){
                return false;
            }
            else {
                return MealsIncluded.lunch;
            }
        }

        public Boolean jantaIncluso(){
            if(MealsIncluded == null){
                return false;
            }
            else {
                return MealsIncluded.dinner;
            }
        }

        public List<Integer> obterFormasDePagamentos() {
            return PaymentPolicies.obterFormasDePagamentos();
        }

        public Datetime obterDataDeCheckIn() {
            return this.EffectiveDate;
        }

        public Boolean aceitaPagamentoEmReal() {
            return (this.CurrencyCode == CURRENCY_CODE_BRL);
        }

        public Boolean aceitaPagamentoEmEuro() {
            return (this.CurrencyCode == CURRENCY_CODE_EUR);
        }

        public Boolean aceitaPagamentoEmDolar() {
            return (this.CurrencyCode == CURRENCY_CODE_USD);
        }

        public Integer obterCurrencyCode() {
            return this.CurrencyCode;
        }

        public boolean aceitaPagamentoEmVoucher() {
            Boolean resp = false;
            for(Integer codPagamento : this.PaymentPolicies.obterFormasDePagamentos()){
                if(codPagamento == GUARANTEE_TYPE_CODE_VOUCHER) {
                    resp = true;
                }
            }

            return resp;
        }
    }

    public class RatePlanDescription {
        public Integer Language;
        public String Description;
    }

    public class MealsIncluded {
        public Boolean Breakfast;
        public Boolean Lunch;
        public Boolean Dinner;
        public Boolean MealPlanIndicator;
        public Integer MealPlanCode;
        public Integer ID;
        public String Name;
        public String Description;
        public Price Price;
        public Integer ServicePricingType;
    }

    public class Price {
        public Decimal AmountBeforeTax;
        public Decimal AmountAfterTax;
        public Integer CurrencyCode;
    }

    public class CancelPenalty implements ObterDisponiblidadeHoteisOmnibeesUseCase.ICancelPenalties {
        public Boolean NonRefundable;
        public DeadLine DeadLine;
        public AmountPercent AmountPercent;
        public PenaltyDescription PenaltyDescription;

        public String obterDescription() {
            return this.PenaltyDescription.Description;
        }
        public Boolean isNonRefundable()
        {
            return this.NonRefundable;
        }
        public DeadLine obterDeadline()
        {
            return this.DeadLine;
        }
        public PenaltyDescription obterPenaltyDescription()
        {
            return this.PenaltyDescription;
        }
        public void setNonRefundable(Boolean NonRefundable)
        {
            this.NonRefundable = NonRefundable;
        }
       
    }

    public class PenaltyDescription implements  ObterDisponiblidadeHoteisOmnibeesUseCase.IPenaltyDescription{
        public String Name;
        public Integer Language;
        public String Description;

        public void setDescription(String Description)
        {
            this.Description = Description;
        }

        public String obterDescription()
        {
            return this.Description;
        }
    }

    public class RatePlanInclusion implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlanInclusions {
        RatePlanInclusionDescription RatePlanInclusionDesciption;

        public RatePlanInclusionDescription obterRatePlanInclusionDescription() {
            return this.RatePlanInclusionDesciption;
        }
    }

    public class RatePlanInclusionDescription implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRatePlanInclusionDescription {
        public String Name;
        public Integer Language;
        public String Description;

        public String obterDescription() { 
            return this.Description; 
        }
    }

    public class Offer {
        public String OfferCode;
        public String RPH;
        public Description Description;
        public List<OfferRule> OfferRules;
        public Discount Discount;
    }

    public class Description {
        public Integer Language;
        public String Description;
    }

    public class OfferRule {
        public Integer MaxAdvancedBookingOffset;
        public Integer MinAdvancedBookingOffset;
    }

    public class Discount {
        public Decimal Percent;
        public Integer ChargeUnitCode;
    }

    public class PaymentPolicies {
        public List<AcceptedPayment> AcceptedPayments { get; set; }

        public List<Integer> obterFormasDePagamentos () {
            List<Integer> formasDePagamento = new List<Integer>();

            for(AcceptedPayment pagamentoAceito : AcceptedPayments){
                Integer formaDePagamento = pagamentoAceito.obterFormaDePagamento();

                formasDePagamento.add(formaDePagamento);
            }

            return formasDePagamento;
        }
    }

    public class AcceptedPayment {
        public Integer RPH;
        public Integer GuaranteeTypeCode;

        public Integer obterFormaDePagamento () {
            return GuaranteeTypeCode;
        }
    }

    public class Comission {
        public Decimal Percent;
    }

    public class ServiceRPH {
        public Boolean IsPerRoom {get; set;}
        public Integer RPH {get; set;}
    }

    public class RoomRate implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRoomRate {
        public Integer RoomStayCandidateRPH;
        public Datetime EffectiveDate;
        public Datetime ExpireDate;
        public Integer RatePlanID;
        public Integer RoomID;
        public RatesType RatesType;
        public Total Total;
        public List<ServiceRPH> ServiceRPHs;
        public TPA_Extensions TPA_Extensions;
        public List<Availability> Availability;

        public void anularServiceRPHsParaEfetuarReserva() {
            this.ServiceRPHs = null;
        }

        public void setTotal (Total total) {
            this.total = total;
        }

        public Decimal getTotalBeforeTax () {
            return Total.getAmountBeforeTax();
        }

        public Integer obterNumeroAdultos () {
            return TPA_Extensions?.OccupationFor?.Adults;
        }

        public Integer obterRoomStayCandidateRPH() {
            return this.RoomStayCandidateRPH;
        }

        public Boolean getAmountIncludingMarkup () {
            return Total.AmountIncludingMarkup;
        }

        public Boolean getAmountIsPackage () {
            return Total.AmountIsPackage;
        }

        public Integer obterNumeroCriancas () {
            return TPA_Extensions?.OccupationFor?.Childs;
        }

        public Decimal getTotalAfterTax () {
            return Total.getAmountAfterTax();
        }
        
        public Datetime getEffectiveDate () {
            return EffectiveDate;
        }
        
        public Datetime getExpireDate () {
            return ExpireDate;
        }

        public Total getTotal () {
            return Total;
        }

        public Integer obterRoomId() {
            return this.RoomID;
        }

        public Integer obterRatePlanId() {
            return this.RatePlanID;
        }

        public Integer obterCurrencyCode() {
            return this.Total.getCurrencyCode();
        }

        public Boolean aceitaPagamentoEmReal() {
            return (this.Total.getCurrencyCode() == CURRENCY_CODE_BRL);
        }

        public Boolean aceitaPagamentoEmEuro() {
            return (this.Total.getCurrencyCode() == CURRENCY_CODE_EUR);
        }

        public Boolean aceitaPagamentoEmDolar() {
            return (this.Total.getCurrencyCode() == CURRENCY_CODE_USD);
        }
        
        public String obterComposicaoRatePlamIdRoomId() {
            return this.RatePlanID?.format() +'-'+  this.RoomID?.format();
        }
    }

    public class Availability {
        public String AvailabilityStatus;
    }

    public class RatesType {
        public List<Rate> Rates;
    }

    public class Rate {
        public Datetime EffectiveDate;
        public Total Total;
        public Integer NumberOfUnits;
    }

    public class TPA_Extensions {
        public Decimal TotalDiscountValue;
        public POS POS;
        public OccupationFor OccupationFor;
    }

    public class POS {
        public List<Source> Sources;
    }

    public class Source {
        public String ISOCountry;
    }

    public class OccupationFor {
        public Integer Adults;
        public Integer Childs;
    }

    public class BasicPropertyInfo {
        public Integer CurrencyCode;
        public Position Position;
        public Address Address;
        public Award Award;
        public HotelRef HotelRef;
        public String ImageURL;

        public void setHotelRef (HotelRef hotelRef) {
            this.HotelRef = hotelRef;
        }
    }

    public class Award {
        public Integer Rating;
    }

    public class Position {
        public String Latitude;
        public String Longitude;
    }

    public class HotelRef {
        public Integer HotelCode;
        public Integer ChainCode;
        public String HotelName;
        public String BrandName;
        public String ChainName;

        public void setHotelCode (Integer hotelCode) {
            this.HotelCode = hotelCode;
        }
    }

    public class HotelReservationsType {
        public List<HotelReservation> HotelReservations;
        public ResGuestsType ResGuestsType;

        public void setHotelReservations (List<HotelReservation> reservasDeHotel) {
            HotelReservations = reservasDeHotel;
        }

        public RoomStay obterDetalhesDaReserva() {
            if(!this.HotelReservations.isEmpty())
            	return this.HotelReservations[0].RoomStaysType.obterDetalhesDaReserva();
            return null;
        }

        public Decimal obterValorAposTaxas() {
            return this.HotelReservations[0].RoomStaysType.obterValorAposTaxas();
        }

        public RoomStaysType obterRoomStaysType() {
            return this.HotelReservations[0].RoomStaysType;
        }

        public List<OmnibeesData.ResGuest> obterHospedesNomeados() {
            if(this.ResGuestsType != null)
            {
                return this.ResGuestsType?.obterHospedesNomeados();
            }
            return this.HotelReservations[0].ResGuestsType?.ResGuests;
        }
    }

    public class HotelReservation {
        public UniqueID UniqueID;

        public Datetime CreateDateTime;
        public Datetime LastModifyDateTime;
        
        public ResStatus ResStatus;
        public ResGlobalInfo ResGlobalInfo;
        public ResGuestsType ResGuestsType;

        public RoomStaysType RoomStaysType;

        public POS POS {get; set;}
        
        public void setCreateDateTime (Datetime createDateTime) {
            this.CreateDateTime = createDateTime;
        }

        public void setLastModifyDateTime (Datetime lastModifyDateTime) {
            this.LastModifyDateTime = lastModifyDateTime;
        }

        public void setResGlobalInfo (ResGlobalInfo resGlobalInfo) {
            this.ResGlobalInfo = resGlobalInfo;
        } 

        public void setResGuestsType (ResGuestsType resGuestsType) {
            this.ResGuestsType = resGuestsType;
        }

        public void setRoomStaysType (RoomStaysType roomStaysType) {
            this.RoomStaysType = roomStaysType;
        }

        public void setResStatus (ResStatus resStatus) {
            this.ResStatus = resStatus;
        }
        
         public void setDefaultPOS() {
            this.POS = montarEntruturaPadraoPOS();
        }
    }

    public class Guarantee {

        public GuaranteeDescription GuaranteeDescription;
        public GuaranteesAcceptedType GuaranteesAcceptedType;
        public DeadLine DeadLine;
        public AmountPercent AmountPercent;
        public Integer GuaranteeCode;

        public void setGuaranteesAcceptedType (GuaranteesAcceptedType guaranteesAcceptedType) {
            this.GuaranteesAcceptedType = guaranteesAcceptedType;
        }
    }

    public class GuaranteeDescription {
        public String Name;
        public Integer Language;
        public String Description;
    }

    public class DeadLine implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDeadLine {
        public Date AbsoluteDeadline;
        public Integer OffsetUnitMultiplier;
        public Integer TimeUnitType;
        public Integer OffsetDropTime;

        public Date obterAbsoluteDeadline() {
            return this.AbsoluteDeadline;
        }

        public Integer obterOffsetUnitMultiplier() {
            return this.OffsetUnitMultiplier;
        }

        public void setAbsoluteDeadline(Date AbsoluteDeadline) {
            this.AbsoluteDeadline = AbsoluteDeadline;
        }

        public void setOffsetUnitMultiplier(Integer OffsetUnitMultiplier) {
            this.OffsetUnitMultiplier = OffsetUnitMultiplier;
        }

        public Date dataLimiteCancelamento() {
            return this.AbsoluteDeadline;
        }
        
        public Integer limiteDiasParaCancelamentoAntesCheckin() {
            return this.OffsetUnitMultiplier;
        }
        
        public Boolean possuiDataLimiteCancelamento() {
            return dataLimiteCancelamento() != null;
        }
        
        public Boolean possuiLimiteDiasParaCancelamentoAntesCheckin() {
            return limiteDiasParaCancelamentoAntesCheckin() != null && limiteDiasParaCancelamentoAntesCheckin() != 0;
        }
    }

    public class AmountPercent {
        public Integer NmbrOfNights;
        public Decimal Amount;
        public Decimal Percent;
        public Integer CurrencyCode;
    }

    public class GuaranteesAcceptedType {
        public List<GuaranteeAccepted> GuaranteesAccepted;

        public void setGuaranteesAccepted (List<GuaranteeAccepted> guaranteesAccepted) {
            this.GuaranteesAccepted = guaranteesAccepted;
        }
    }

    public class GuaranteeAccepted {
        public Integer RPH;
        public Integer GuaranteeTypeCode;
        // public PaymentCard;
        // public GuaranteeID;

        public void setGuaranteeTypeCode (Integer guaranteeTypeCode) {
            this.GuaranteeTypeCode = guaranteeTypeCode;
        }
    }

    public class ResGlobalInfo {
        public Total Total;
        public Guarantee Guarantee;
        public HotelReservationsIDsType HotelReservationsIDsType;
        public CommentsType CommentsType;

        public void setTotal (Total total) {
            this.Total = total;
        } 

        public void setGuarantee (Guarantee guarantee) {
            this.Guarantee = guarantee;
        }

        public void setHotelReservationsIDsType(HotelReservationsIDsType hotelReservationsIDsType) {
            this.HotelReservationsIDsType = hotelReservationsIDsType;
        }

        public void setCommentsType(CommentsType commentsType) {
            this.CommentsType = commentsType;
        }

        public Decimal getTotalAmountAfterTax () {
            if(this.Total.isBRCurrency())
                return this.Total.getAmountAfterTax();

            return (ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal() * this.Total.getAmountAfterTax()).setScale(2);
        }

        
 
    }

    public class CommentsType {
        public List<Comment> Comments;

        public void setComments(List<Comment> comments) {
            this.Comments = comments;
        }
    }

    public class Comment {
        public String Description;

        public Comment(String Description) {
            this.Description = Description;
        }
    }

    public class HotelReservationsIDsType {
        public List<HotelReservationID> HotelReservationIDs;

        public void setHotelReservationIDs(List<HotelReservationID> hotelReservationIDs) {
            this.HotelReservationIDs = hotelReservationIDs;
        }
    }

    public class HotelReservationID {
        public String ResID_Type;
        public String ResID_Value;

        public HotelReservationID(String ResID_Value) {
            this.ResID_Type = '25';
            this.ResID_Value = ResID_Value;
        }
    }

    public class Total {
        public Decimal AmountBeforeTax;
        public Decimal AmountAfterTax;
        public Boolean AmountIncludingMarkup;
        public Boolean AmountIsPackage;
        public Integer ChargeType;
        public Integer CurrencyCode;
        public TPA_Extensions TPA_Extensions;

        public void setAmountBeforeTax (Decimal AmountBeforeTax) {
            this.AmountBeforeTax = AmountBeforeTax;
        }

        public void setAmountAfterTax (Decimal AmountAfterTax) {
            this.AmountAfterTax = AmountAfterTax;
        }

        public void setAmountIsPackage (Boolean amountIsPackage) {
            this.AmountIsPackage = amountIsPackage;
        }

        public void setAmountIncludingMarkup (Boolean amountIncludingMarkup) {
            this.AmountIncludingMarkup = amountIncludingMarkup;
        }

        public void setChargeType (Integer chargeType) {
            this.ChargeType = chargeType;
        }

        public void setCurrencyCode (Integer currencyCode) {
            this.CurrencyCode = currencyCode;
        }

        // public Boolean getAmountIncludingMarkup () {
        //     return AmountIncludingMarkup;
        // }

        // public Boolean getAmountIsPackage () {
        //     return AmountIsPackage;
        // }

        public Decimal getAmountAfterTax () {
            return AmountAfterTax;
        }

        public Decimal getAmountBeforeTax () {
            return AmountBeforeTax;
        }

        public Integer getCurrencyCode() {
            return this.CurrencyCode;
        }

        public Boolean isBRCurrency() {
            return this.CurrencyCode == CURRENCY_CODE_BRL;
        }

        public Decimal obterValorConvertido() {
            Decimal valor = this.AmountAfterTax != null ? this.AmountAfterTax : 0;
            Integer codigoMoeda = this.CurrencyCode;

            if (codigoMoeda != null) {
                Decimal fatorConversao = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(codigoMoeda)).Cambio__c;
                valor = valor * fatorConversao;
            }

            return valor;
        }
    }

    public class ResStatus {
        public Integer PMS_ResStatusType;
        public Integer TransactionActionType;

        public void setTransactionActionType (Integer transactionActionType) {
            this.TransactionActionType = transactionActionType;
        }
    }

    public class UniqueID {
        public String ID;
        public Integer Type;

        public String obterID () {
            return ID;
        }

        public void setID(String id) {
            this.ID = id;
        }

        public void setType(Integer type) {
            this.Type = type;
        }
    }

    public class ResGuestsType {
        public List<ResGuest> ResGuests;

        public void setResGuests (List<ResGuest> resGuests) {
            this.ResGuests = resGuests;
        }

        public List<ResGuest> obterHospedesNomeados() {
            return this.ResGuests;
        }
    }

    public class ResGuest {
        public Integer Age;
        public Integer AgeQualifyingCode;
        public Boolean PrimaryIndicator;
        public Profiles Profiles;
        public Integer ResGuestRPH;

        public String obterNomeDoHospede(){
            return Profiles.obterNomeDoHospede();
        }

        public void setAge (Integer age) {
            this.Age = age;
        }
        
        public void setAgeQualifyingCode (Integer ageQualifyingCode) {
            this.AgeQualifyingCode = ageQualifyingCode;
        }

        public void setPrimaryIndicator (Boolean primaryIndicator) {
            this.PrimaryIndicator = primaryIndicator;
        }

        public void setProfiles (Profiles profiles) {
            this.Profiles = profiles;
        }

        public void setResGuestRPH (Integer resGuestRPH) {
            this.ResGuestRPH = resGuestRPH;
        }

        public Boolean getPrimaryIndicator() {
            return this.PrimaryIndicator;
        }
    }

    public class Profiles {
        public List<ProfileInfo> ProfileInfos;

        public String obterNomeDoHospede(){
            return this.ProfileInfos[0].obterNomeDoHospede();
        }

        public void setProfileInfos (List<ProfileInfo> profileInfos) {
            this.ProfileInfos = profileInfos;
        }
    }

    public class ProfileInfo {
        public Profile Profile;

        public String obterNomeDoHospede(){
            return this.Profile.Customer.PersonName.GivenName;
        }

        public void setProfile (Profile profile) {
            this.Profile = profile;
        }
    }

    public class Profile {
        public Customer Customer;

        public void setCustomer (Customer customer) {
            this.Customer = customer;
        }
    }

    public class Customer {
        public PersonName PersonName;

        public void setPersonName (PersonName personName) {
            this.PersonName = personName;
        }
    }

    public class PersonName {
        public String GivenName;
        public String Surname;

        public void setGivenName (String givenName) {
            this.GivenName = givenName;
        }

        public void setSurname (String surname) {
            this.Surname = surname;
        }        
    }

    public class HotelResModifiesType {
        public List<HotelResModify> HotelResModifies;

        public void setHotelResModifiesType(List<HotelResModify> hotelResModifies) {
            this.HotelResModifies = hotelResModifies;
        }

        public Decimal getAmountAfterTax() {
            return this.HotelResModifies[0].getAmountAfterTax();
        }

        public Decimal getTotalAmountAfterTax() {
            return this.HotelResModifies[0].getTotalAmountAfterTax();
        }
    }

    public class HotelResModify {
        public ResGuestsType ResGuestsType;
        public RoomStaysType RoomStaysType;
        public ResGlobalInfo ResGlobalInfo;

        public UniqueID UniqueID;

        public void setResGuestsType(ResGuestsType resGuestsType) {
            this.ResGuestsType = resGuestsType;
        }

        public void setRoomStaysType(RoomStaysType roomStaysType) {
            this.RoomStaysType = roomStaysType;
        }
        
        public void setResGlobalInfo(ResGlobalInfo resGlobalInfo) {
            this.ResGlobalInfo = resGlobalInfo;
        }

        public void setUniqueID(UniqueID uniqueID) {
            this.UniqueID = uniqueID;
        }

        public Decimal getAmountAfterTax () {
            return this.RoomStaysType.getAmountAfterTax();
        }

        public Decimal getTotalAmountAfterTax () {
            return this.ResGlobalInfo.getTotalAmountAfterTax();
        }
    }
    
    public static POS montarEntruturaPadraoPOS(){
        POS pos = new POS();
        Source source = new Source();
        source.ISOCountry = ConfiguracaoEmpresaUtils.obterIsoCountry();
        pos.Sources = new List<Source>{source};
        return pos;
    }

    public class WarningsType {
        public List<Warning> Warnings { get; set; }
    }

    public class Warning {
        public String ShortText { get; set; }
    }

    public class ErrorsType {
        public List<Error> Errors { get; set; }
    }

    public class Error {
        public String ShortText { get; set; }
    }

    public class Success {}
}