public class ObterReservaOmnibeesCallout extends BaseCallOut implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesCallout {
    Log log;

    public ObterReservaOmnibeesCallout(Log log) {
        this.log = log;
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
        public HotelReservationsType HotelReservationsType { get; set; }

        public RoomStay obterDetalhesDaReserva() {
            return this.HotelReservationsType.obterDetalhesDaReserva();
        }
    }

    public class HotelReservationsType {
        public List<HotelReservation> HotelReservations { get; set; }

        public RoomStay obterDetalhesDaReserva() {
            return this.HotelReservations.isEmpty() ? null : this.HotelReservations[0].obterDetalhesDaReserva();
        }
    }

    public class HotelReservation {
        public RoomStaysType RoomStaysType { get; set; }

        public RoomStay obterDetalhesDaReserva() {
            return this.RoomStaysType.obterDetalhesDaReserva();
        }
    }

    public class RoomStaysType {
        public List<RoomStay> RoomStays { get; set; }

        public RoomStay obterDetalhesDaReserva() {
            return this.RoomStays[0];
        }
    }

    public class RoomStay implements CancelarReservaOmnibeesUseCase.IDetalhesDaReserva {
        public BasicPropertyInfo BasicPropertyInfo { get; set; }
        public List<RoomRate> RoomRates { get; set; }

        public Integer obterCodigoDoHotel() {
            return this.BasicPropertyInfo.HotelRef.HotelCode;
        }

        public DateTime obterDataDeCheckIn() {
            return this.RoomRates[0].EffectiveDate;
        }

        public DateTime obterDataDeCheckOut() {
            return this.RoomRates[0].ExpireDate;
        }
    }

    public class BasicPropertyInfo {
        public HotelRef HotelRef { get; set; }
    }

    public class HotelRef {
        public Integer HotelCode { get; set; }
    }

    public class RoomRate {
        public DateTime EffectiveDate { get; set; }
        public DateTime ExpireDate { get; set; }
    }
}