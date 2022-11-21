public class DisponibilidadeHoteisOmnibeesCallout extends BaseCallOut implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesCallOut,
                                                                                 AlterarReservaOmnibeesUseCase.IDisponibilidadeAlteracaoOmnibeesCallOut
{
    Log log;

    private static final String ADULT = 'Adult';
    private static final String CHILD = 'Child';

    public DisponibilidadeHoteisOmnibeesCallout() {
        this.log = new Log();
    }

    public DisponibilidadeHoteisOmnibeesCallout(Log log) {
        this.log = log;
    }

    public HotelAvailResponse obter(ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao) {
        HotelAvailRequest disponibilidade = new HotelAvailRequestConverter().converterDa(requisicao);
        return enviar(disponibilidade);
    }

    // public HotelAvailResponse obter(Entrada entrada) {
    //     HotelAvailRequest disponibilidade = new HotelAvailRequestConverter().converterDa(entrada);
    //     return enviar(disponibilidade);
    // }

    private HotelAvailResponse enviar(HotelAvailRequest disponibilidade) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ObterDisponibilidadeDeHoteisOmnibees')
            .setBody(JSON.serialize(disponibilidade).replace('"End_x"', '"End"'))
            .setHeader(disponibilidade.obterCabecalhos())
            .send();
        System.debug('ResponseGetHotelAvail: ' + response.getBody());
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_OMNIBEES);

        System.debug('GABRIEL >>>> Número da página enviada na requisição >>>> ' + disponibilidade.PageNumber);
        System.debug('GABRIEL >>>> Indentificador da resposta no cache (HotelAvailId) enviado na requisição >>>> ' + disponibilidade.HotelAvailId);

        System.debug('GABRIEL >>>> Amenidades do hotel enviadas na requisição >>>> ' + JSON.serialize(disponibilidade.HotelAmenities));
        System.debug('GABRIEL >>>> Amenidades do quarto enviadas na requisição >>>> ' + JSON.serialize(disponibilidade.RoomAmenities));
        System.debug('GABRIEL >>>> Regimes de alimentação enviados na requisição >>>> ' + disponibilidade.MealsIncluded);

        HotelAvailResponse hotelAvailResponse = (HotelAvailResponse) JSON.deserialize(response.getBody(), HotelAvailResponse.class);
        System.debug('GABRIEL >>>> Quantidade total de páginas disponíveis para o MaxResponses informado >>>> ' + hotelAvailResponse.obterQuantidadeTotalDePaginas());
        System.debug('GABRIEL >>>> Total geral de RoomStays(itens de página) da resposta sem aplicar paginação >>>> ' +  hotelAvailResponse.obterQuantidadeTotalDeEstadiaEmQuartos());
        System.debug('GABRIEL >>>> Total de RoomStays(itens de página) contidos na página >>>> ' + hotelAvailResponse.obterQuantidadeDeEstadiaEmQuartosNaPagina());
        System.debug('GABRIEL >>>> Identificador da resposta na cache (identificador da transação) >>>>' + hotelAvailResponse.obterIdentificadorDaResposta());
        System.debug('GABRIEL >>>> Resposta veio do cache? >>>> ' + hotelAvailResponse.CacheResponse);
        // System.debug('GABRIEL >>>> Amenidades do hotel >>>> ' + JSON.serializePretty(hotelAvailResponse.HotelAmenities));
        // System.debug('GABRIEL >>>> Amenidades dos quartos >>>> ' + JSON.serializePretty(hotelAvailResponse.RoomAmenities));
        // System.debug('GABRIEL >>>> hotelAvailResponse na callout >>>> ' + JSON.serialize(hotelAvailResponse));

        return hotelAvailResponse;
    }

    public void salvarLog() {
        this.log.salvar();
    }

    public Log__c obterLog()
    {
        return this.log.getLog();
    }   

    // public class Entrada {
    //     private Integer codigoDoHotel;
    //     // private Integer codigoDaCidade;
    //     private Date dataCheckIn;
    //     private Date dataCheckOut;
    //     private List<HospedesOmnibees> hospedes;
    //     private String numeroDaReserva;
    //     private String numeroDoQuarto;
    //     private Boolean isModify;

    //     public Integer getCodigoDoHotel() {return this.codigoDoHotel;}
    //     public Date getDataDeCheckIn() {return this.dataCheckIn;}
    //     public Date getDataDeCheckOut() {return this.dataCheckOut;}
    //     public List<HospedesOmnibees> getHospedes() {return this.hospedes;}
    //     public String getNumeroDaReserva() {return this.numeroDaReserva;}
    //     public String getNumeroDoQuarto() {return this.numeroDoQuarto;}
    //     public Boolean getIsModify() {return this.isModify;}

    //     public void setCodigoDoHotel(Integer codigoDoHotel) {this.codigoDoHotel = codigoDoHotel;}
    //     public void setDataCheckIn(Date dataCheckIn) {this.dataCheckIn = dataCheckIn;}
    //     public void setDataCheckOut(Date dataCheckOut) {this.dataCheckOut = dataCheckOut;}
    //     public void setHospedes(List<HospedesOmnibees> hospedes) {this.hospedes = hospedes;}
    //     public void setNumeroDaReserva(String numeroDaReserva) {this.numeroDaReserva = numeroDaReserva;}
    //     public void setNumeroDoQuarto(String numeroDoQuarto) {this.numeroDoQuarto = numeroDoQuarto;}
    //     public void setIsModify(Boolean isModify) {this.isModify = isModify;}
    // }

    public class HotelAvailRequest extends RequisicaoOmnibees {
        public HotelSearchCriteria HotelSearchCriteria { get; set; }
        public Boolean AvailRatesOnly = true;
        public Boolean BestOnly = false;
        public Boolean OnRequestInd = false; //novo
        public Boolean IsModify; //novo
        //public String RequestedCurrency = 'BRL';

        // Melhoria: GetHotelAvailCustom ---- Gabriel Oliveira - 11/10/22 
        public Integer MaxResponses = ConfiguracaoEmpresaUtils.obterQuantidadeMaximaDeHoteisPorPagina();
        public Integer PageNumber; // será dinâmico, informado pelo front-end
        public String HotelAvailId; //Identificador da resposta na cache, deverá ser enviado para obter as proximas paginas armazenadas em cache na xnet.

        public List<HotelAmenity> HotelAmenities { get; set; }
        public List<RoomAmenity> RoomAmenities { get; set; }
        public List<Integer> MealsIncluded { get; set; } //filtros de regime de alimentação
        // FIM - Melhoria: GetHotelAvailCustom ---- Gabriel Oliveira - 11/10/22

        public OmnibeesData.POS POS {get; set;}
    }

    public class HotelAmenity implements ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel {
        public String Code { private get; set; }
        public String HotelAmenity { private get; set; }

        public String obterCodigo() {
            return this.Code;
        }

        public String obterAmenidade() {
            return this.HotelAmenity;
        }
    }

    public class RoomAmenity implements ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto {
        public string Code { private get; set; }
        public String RoomAmenity { private get; set; }

        public String obterCodigo() {
            return this.Code;
        }

        public String obterAmenidade() {
            return this.RoomAmenity;
        }
    }

    private class HotelAvailRequestConverter {

        private HotelAvailRequest converterDa(ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao) {
            HotelAvailRequest hotelAvailRequest = new HotelAvailRequest();
            HotelSearchCriteria hotelSearchCriteria = new HotelSearchCriteria();
            Criterion criterion = new Criterion();
            //criterion.TPA_Extensions = new TpaExtensions();

            hotelAvailRequest.PageNumber = requisicao.getNumeroDaPagina();
            hotelAvailRequest.HotelAvailId = requisicao.getIdentificadorDaResposta();
            hotelAvailRequest.MealsIncluded = requisicao.getRegimesDeAlimentacao();

            hotelAvailRequest.IsModify = requisicao.getIsModify();
            hotelAvailRequest.POS = OmnibeesData.montarEntruturaPadraoPOS();
            hotelAvailRequest.HotelSearchCriteria = hotelSearchCriteria;

            hotelAvailRequest.HotelSearchCriteria.Criterion = criterion;
            
            if(requisicao.getIsModify() != null && requisicao.getIsModify())
            {
                hotelAvailRequest.IsModify = true;
                hotelAvailRequest.OnRequestInd = false;
                criterion.ProfilesType = new ProfilesType();
                criterion.ProfilesType.ProfileInfos = converterInformacoesDoPerfil(requisicao.getNumeroDaReserva());
                hotelAvailRequest.HotelSearchCriteria.Criterion = criterion;

                hotelAvailRequest.HotelSearchCriteria.Criterion.RoomStayCandidatesType = converterQuartos(
                    requisicao.getQuartos(),
                    requisicao.getNumeroDaReserva() + '/' + requisicao.getNumeroDoQuarto()
                );                
            }else
            {
                hotelAvailRequest.HotelSearchCriteria.Criterion.Address = converterEndereco(requisicao);
                hotelAvailRequest.HotelSearchCriteria.Criterion.RoomStayCandidatesType = converterQuartos(requisicao.getQuartos(), null);
            }

            hotelAvailRequest.HotelSearchCriteria.Criterion.HotelRefs = converterHotel(requisicao.getCodigoDoHotel());

            hotelAvailRequest.HotelSearchCriteria.Criterion.StayDateRange = converterDatas(requisicao.getDataDeCheckIn(), requisicao.getDataDeCheckOut());

            hotelAvailRequest.HotelAmenities = converterAmenidadesDoHotel(requisicao.getAmenidadesDoHotel());
            hotelAvailRequest.RoomAmenities = converterAmenidadesDosQuartos(requisicao.getAmenidadesDosQuartos());

            return hotelAvailRequest;
        }

        private Address converterEndereco(ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao requisicao) {
            Address address = new Address();

            if(requisicao.getCodigoDaCidade() == null) {
                return address;
            }

            address.CityCode = requisicao.getCodigoDaCidade();

            return address;
        }

        private List<HotelRef> converterHotel(Integer codigoDoHotel) {
            HotelRef hotelRef = new HotelRef();

            if(codigoDoHotel == null) {
                return new List<HotelRef>();
            }

            hotelRef.HotelCode = codigoDoHotel;

            return new List<HotelRef>{hotelRef};
        }

        private StayDateRange converterDatas(Date dataDeCheckIn, Date dataDeCheckOut) {
            System.debug('JOHN -> 2' + dataDeCheckIn);
            System.debug('JOHN -> 3' + dataDeCheckOut);
            StayDateRange stayDateRange = new StayDateRange();
            stayDateRange.Start = dataDeCheckIn;
            stayDateRange.End_x = dataDeCheckOut;
            System.debug('JOHN -> 4' + stayDateRange.Start);
            System.debug('JOHN -> 5' + stayDateRange.End_x);
            return stayDateRange;
        }

        private RoomStayCandidatesType converterQuartos(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IQuarto> quartos, String numReservaEQuarto) {
            RoomStayCandidatesType roomStayCandidatesType = new RoomStayCandidatesType();
            List<RoomStayCandidate> roomStayCandidates = new List<RoomStayCandidate>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IQuarto quarto : quartos) {
                RoomStayCandidate roomStayCandidate = new RoomStayCandidate();
                roomStayCandidate.Quantity = 1;
                roomStayCandidate.RPH = quartos.indexOf(quarto);
                if(String.isNotBlank(numReservaEQuarto))
                {
                    roomStayCandidate.BookingCode = numReservaEQuarto;
                }

                GuestCountsType guestCountsType = criarHospedes(quarto);
                roomStayCandidate.GuestCountsType = guestCountsType;

                roomStayCandidates.add(roomStayCandidate);
            }

            roomStayCandidatesType.RoomStayCandidates = roomStayCandidates;

            return roomStayCandidatesType;
        }

        private GuestCountsType criarHospedes(ObterDisponiblidadeHoteisOmnibeesUseCase.IQuarto quarto) {
            GuestCountsType guestCountsType = new GuestCountsType();
            List<GuestCount> guestCounts = new List<GuestCount> {criarHospedeAdulto(quarto.getAdultos())};

            if(quarto.getCriancas() != null) {
                for (ObterDisponiblidadeHoteisOmnibeesUseCase.ICrianca crianca : quarto.getCriancas()) {
                    GuestCount guestCount = criarHospedeCrianca(crianca.getIdade());
    
                    guestCounts.add(guestCount);
                }
            }

            guestCountsType.GuestCounts = guestCounts;

            return guestCountsType;
        }

        private GuestCount criarHospedeAdulto(Integer qtdAdultos) {
            GuestCount guestCount = new GuestCount();
            guestCount.AgeQualifyCode = ADULT;
            guestCount.Count = qtdAdultos;

            return guestCount;
        }

        private GuestCount criarHospedeCrianca(Integer idadeDaCrianca) {
            GuestCount guestCount = new GuestCount();
            guestCount.Age = idadeDaCrianca;
            guestCount.AgeQualifyCode = CHILD;
            guestCount.Count = 1;

            return guestCount;
        }

        private List<HotelAmenity> converterAmenidadesDoHotel(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel> amenidadesDosHoteis) {
            if(amenidadesDosHoteis == null || amenidadesDosHoteis.isEmpty()) {return null;}

            List<HotelAmenity> hotelAmenities = new List<HotelAmenity>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel amenidade : amenidadesDosHoteis) {
                HotelAmenity hotelAmenity = new HotelAmenity();
                hotelAmenity.Code = amenidade.obterCodigo();
                // hotelAmenity.HotelAmenity = amenidade.obterAmenidade(); //na requisição só é necessário enviar o código

                hotelAmenities.add(hotelAmenity);
            }

            return hotelAmenities;
        }

        private List<RoomAmenity> converterAmenidadesDosQuartos(List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto> amenidadesDosQuartos) {
            if(amenidadesDosQuartos == null || amenidadesDosQuartos.isEmpty()) {return null;}

            List<RoomAmenity> roomAmenities = new List<RoomAmenity>();

            for(ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto amenidade : amenidadesDosQuartos) {
                RoomAmenity roomAmenity = new RoomAmenity();
                roomAmenity.Code = amenidade.obterCodigo();
                // roomAmenity.RoomAmenity = amenidade.obterAmenidade(); //na requisição só é necessário enviar o código

                roomAmenities.add(roomAmenity);
            }

            return roomAmenities;
        }

        private List<ProfileInfo> converterInformacoesDoPerfil(String numeroDaReserva) {
            ProfileInfo profileInfo = new ProfileInfo();
            UniqueID uniqueID = new UniqueID();
            uniqueID.ID = numeroDaReserva;
            profileInfo.UniqueID = uniqueID;

            return new List<ProfileInfo> {profileInfo};
        }

        private GuestCountsType criarHospedes(HospedesOmnibees hospede) {
            GuestCountsType guestCountsType = new GuestCountsType();
            List<GuestCount> guestCounts = new List<GuestCount> {criarHospedeAdulto(hospede.getAdultos())};

            if(hospede.getCriancas() != null) {
                for (CriancaOmnibees crianca : hospede.getCriancas()) {
                    GuestCount guestCount = criarHospedeCrianca(crianca.getIdade());

                    guestCounts.add(guestCount);
                }
            }

            guestCountsType.GuestCounts = guestCounts;

            return guestCountsType;
        }
        // parte nova acaba aqui
    }
    
    public class HotelSearchCriteria {
        public Boolean AvailableOnlyIndicator = true;
        public Criterion Criterion { get; set; }
    }

    public class Criterion {
        public Address Address { get; set; }
        public StayDateRange StayDateRange { get; set; }
        public RoomStayCandidatesType RoomStayCandidatesType { get; set; }
        public List<HotelRef> HotelRefs { get; set; }
        public TpaExtensions TPA_Extensions { get; set; }
        public ProfilesType ProfilesType { get; set; } //novo
    }

    public class Address {
        public Integer CityCode { get; set; }
        public String AddressLine { get; set; }
    }

    public class TpaExtensions {
        public final Boolean AmountIncludingMarkup = false;
        public final Boolean AmountNotIncludingMarkup = true; 
    }

    public class StayDateRange {
        public Date Start { get; set; }
        public Date End_x { get; set; }
    }

    public class RoomStayCandidatesType {
        public List<RoomStayCandidate> RoomStayCandidates { get; set; }
    }

    public class RoomStayCandidate {
        public GuestCountsType GuestCountsType { get; set; }
        public Integer Quantity { get; set; }
        public Integer RPH { get; set; }
        public String BookingCode { get; set; } //novo
    }

    public class GuestCountsType {
        public List<GuestCount> GuestCounts { get; set; }
    }

    public class GuestCount {
        public String AgeQualifyCode { get; set; }
        public Integer Count { get; set; }
        public Integer Age { get; set; }
    }

    public class ProfileInfo { //novo
        public UniqueID UniqueID { get; set; }
    }

    public class ProfilesType { //novo
        public List<ProfileInfo> ProfileInfos { get; set; }
    }

    public class UniqueID { //novo
        public String ID { get; set; }
        public final String Type = 'Reservation';
    }

    public class HotelAvailResponse implements ObterDisponiblidadeHoteisOmnibeesUseCase.IDisponibilidadeHoteisOmnibeesResponse, 
                                               AlterarReservaOmnibeesUseCase.IDisponibilidadeAlteracaoOmnibeesResponse 
    {
        public String EchoToken { get; set; }
        public DateTime TimeStamp { get; set; }
        public RoomStaysType RoomStaysType { get; set; }

        // Melhoria: GetHotelAvailCustom ---- Gabriel Oliveira - 11/10/22 
        // OBS: Será implementado na US de paginação/scroll infinito

        private Integer PageNumberCount; 
        //Quantidade total de páginas disponíveis para o MaxResponses informado.
        private Integer GlobalRoomStaysCount; 
        //Total geral de RoomStays(itens de página) da resposta sem aplicar paginação.
        private Integer PageRoomStaysCount; 
        //Total de RoomStays(itens de página) contidos na página. Geralmente vai ter o mesmo valor de MaxResponses, mas na última pagina pode apresentar valor inferior.
        private String HotelAvailId;
        //Identificador da resposta na cache, deverá ser enviado para obter as proximas paginas armazenadas em cache na xnet.

        private Boolean CacheResponse;
        // Indica se resposta veio a partir da cache(true) ou não(false).
        // Vou precisar utilizar?

        private List<HotelAmenity> HotelAmenities { get; set; }
        private List<RoomAmenity> RoomAmenities { get; set;}

        public Integer obterQuantidadeTotalDePaginas() {
            return this.PageNumberCount;
        }

        public Integer obterQuantidadeTotalDeEstadiaEmQuartos() {
            return this.GlobalRoomStaysCount;
        }

        public Integer obterQuantidadeDeEstadiaEmQuartosNaPagina() {
            return this.PageRoomStaysCount;
        }

        public String obterIdentificadorDaResposta() {
            return this.HotelAvailId;
        }

        public List<HotelAmenity> obterTodasAsAmenidadesDoHotel() {
            return this.HotelAmenities;
        }

        public List<RoomAmenity> obterTodasAsAmenidadesDosQuartosDoHotel() {
            return this.RoomAmenities;
        }

        // Para chamadas para outras páginas, se deve preencher MaxResponses, PageNumber e HotelAvailId.

        // FIM - Melhoria: GetHotelAvailCustom ---- Gabriel Oliveira - 11/10/22 

        public List<OmnibeesData.RoomStay> obterEstadiaEmQuartos() {
            if(this.RoomStaysType == null) {
                return new List<OmnibeesData.RoomStay>();
            }

            return this.RoomStaysType.RoomStays;
        }

        public Boolean podeAlterarReserva() {
            if(this.RoomStaysType == null || this.RoomStaysType.RoomStays.isEmpty()) {
                return false;
            }
            return true;
        }
    }

    public class RoomStaysType {
        @testVisible
        public List<OmnibeesData.RoomStay> RoomStays { get; set; }
    }

    private class Total {
        private Decimal AmountAfterTax { get; set; }
    }

    @TestVisible
    private class PaymentPolicies {
        @TestVisible
        private List<AcceptedPayment> AcceptedPayments { get; set; }
        
        @TestVisible
        private List<Integer> obterFormasDePagamentos(){
            List<Integer> formasDePagamento = new List<Integer>();

            for(AcceptedPayment pagamentoAceito : AcceptedPayments){
                Integer formaDePagamento = pagamentoAceito.obterFormaDePagamento();

                formasDePagamento.add(formaDePagamento);
            }

            return formasDePagamento;
        }
    }
    
    @TestVisible
    private class AcceptedPayment {
        @TestVisible
        private Integer GuaranteeTypeCode {get; set;}
        
        @TestVisible
        private Integer obterFormaDePagamento() {
            return GuaranteeTypeCode;
        }
    }

    public class BasicPropertyInfo {
        public String ImageURL { get; set; }
        public HotelRef HotelRef { get; set; }
        public Address Address { get; set; }
        public Position Position {get; set; }
    }

    public class Position {
        String Latitude;
        String Longitude;
    }

    public class HotelRef {
        public Integer HotelCode { get; set; }
    }
}