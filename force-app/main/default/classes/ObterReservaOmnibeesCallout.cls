public class ObterReservaOmnibeesCallout extends BaseCallOut implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesCallout {
    Log log;

    public ObterReservaOmnibeesCallout(Log log) {
        this.log = log;
    }

    public ObterReservaOmnibeesCallout() {
        this.log = new Log();
    }    

    public GetBookingsResponse obter(String numeroDaReserva) {

        GetBookingsRequest requisicao = new GetBookingsRequest();
        requisicao.definirNumeroDaReserva(numeroDaReserva);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ObterReservasDeHoteisOmnibees')
            .setBody(requisicao.converterParaJSON())
            .setHeader(requisicao.obterCabecalhos())
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_OMNIBEES);
        return (GetBookingsResponse) JSON.deserialize(response.getBody(), GetBookingsResponse.class);
    }

    public void salvarLog() {
        this.log.salvar();
    }

    public class GetBookingsRequest extends RequisicaoOmnibees {

        public UniqueID UniqueID { get; set; }

        public GetBookingsRequest() {
            this.UniqueID = new UniqueID();
        }

        private void definirNumeroDaReserva(String numeroDaReserva) {
            this.UniqueID.ID = numeroDaReserva;
        }
    }

    public class UniqueID {
        public string ID { get; set; }
        public final string Type = 'Reservation';
    }

    public class GetBookingsResponse implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse {
        public OmnibeesData.HotelReservationsType HotelReservationsType { get; set; }
        public OmnibeesData.RoomStay RoomStay { get; set; }
        public OmnibeesData.RoomStayCandidate RoomStayCandidate { get; set; }
        public OmnibeesData.ResGuest ResGuest { get; set; }
        public String TransactionIdentifier { get; set; }


        public OmnibeesData.RoomStay obterDetalhesDaReserva() {
            return this.HotelReservationsType.obterDetalhesDaReserva();
        }

        public Decimal obterValorAposTaxas() {
            return this.HotelReservationsType.obterValorAposTaxas();
        }

        public List<OmnibeesData.ResGuest> obterHospedesNomeados() {
            return this.HotelReservationsType.obterHospedesNomeados();
        }

        public OmnibeesData.RoomStaysType obterRoomStaysType() {
            return this.HotelReservationsType.obterRoomStaysType();
        }

        public OmnibeesData.GuestCountsType obterGuestCountsType() {
            return this.RoomStayCandidate?.obterGuestCountsType();
        }

        public List<OmnibeesData.RoomRate> obterRoomRates() {
            return this.RoomStay?.obterRoomRates();
        }

        public String obterNomeDoHospede() {
            return this.ResGuest?.obterNomeDoHospede();
        }
    }

    public class ObterReservaOmnibeesCalloutException extends Exception {}
}