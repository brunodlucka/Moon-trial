public class CancelarReservaOmnibeesCallout extends BaseCallOut implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesCallout {

    private static final Integer RESERVA_CANCELADA_COM_SUCESSO = 0;

    Log log;

    public CancelarReservaOmnibeesCallout(Log log) {
        this.log = log;
    }

    public SendHotelResCancelResponse cancelar(ICancelarReservaOmnibeesParametros parametros) {

        SendHotelResCancelRequest requisicao = new CancelarReservaRequestConverter(parametros).converter();

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CancelarReservaDeHotelOmnibees')
            .setBody(requisicao.converterParaJSON().replace('"End_x"', '"End"'))
            .setHeader(requisicao.obterCabecalhos())
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_OMNIBEES);
        return (SendHotelResCancelResponse) JSON.deserialize(response.getBody(), SendHotelResCancelResponse.class);
    }

    public void salvarLog(Id resgateId) {
        this.log.setResgateId(resgateId);
        this.log.salvar();
    }

    public class SendHotelResCancelRequest extends RequisicaoOmnibees {
        public List<UniqueID> UniqueID { get; set; }
        public Verification Verification { get; set; }
        public String CancelType { get;set; }
        public List<Segment> Segment { get;set; }
    }

    public class UniqueID {
        public String ID { get; set; }
        public final String Type = 'Reservation';
    }

    public class Verification {
        public HotelRef HotelRef { get; set; }
        public ReservationTimeSpan ReservationTimeSpan { get; set; }
    }

    public class HotelRef {
        public Integer HotelCode { get; set; }
    }

    public class ReservationTimeSpan {
        public Datetime Start { get; set; }
        public Datetime End_x { get; set; }
    }

    public class Segment {
        public String ItinSegNbr { get;set; }
        public String Status { get;set; }
    }

    private class CancelarReservaRequestConverter {
        ICancelarReservaOmnibeesParametros parametros;

        public CancelarReservaRequestConverter(ICancelarReservaOmnibeesParametros parametros) {
            this.parametros = parametros;
        }

        private SendHotelResCancelRequest converter() {
            SendHotelResCancelRequest sendHotelResCancelRequest = new SendHotelResCancelRequest();
            List<UniqueID> uniqueIDs = converterCodigoDaReserva();

            HotelRef hotelRef = converterCodigoDoHotel();

            Verification verification = new Verification();
            verification.HotelRef = hotelRef;

            ReservationTimeSpan reservationTimeSpan = converterDatas();

            verification.ReservationTimeSpan = reservationTimeSpan;

            sendHotelResCancelRequest.Verification = verification;

            sendHotelResCancelRequest.UniqueID = uniqueIDs;

            // utilizado pelo processo de cancelamento de quarto
            if (this.parametros instanceof CancelarQuartoOmnibeesUseCase.ParametrosProcesso) {
                sendHotelResCancelRequest.CancelType = 'CancelRoom';
                sendHotelResCancelRequest.Segment = criarListaDeSegmentos();
            }

            return sendHotelResCancelRequest;
        }

        private List<UniqueID> converterCodigoDaReserva() {
            UniqueID uniqueID = new UniqueID();
            uniqueID.ID = this.parametros.obterNumeroDaReserva();

            return new List<UniqueID> {uniqueID};
        }

        private HotelRef converterCodigoDoHotel() {
            HotelRef hotelRef = new HotelRef();
            hotelRef.HotelCode = this.parametros.obterCodigoDoHotel();

            return hotelRef;
        }

        private ReservationTimeSpan converterDatas() {
            ReservationTimeSpan reservationTimeSpan = new ReservationTimeSpan();
            reservationTimeSpan.Start = this.parametros.obterDataDeCheckIn();
            reservationTimeSpan.End_x = this.parametros.obterDataDeCheckOut();

            return reservationTimeSpan;
        }

        private List<Segment> criarListaDeSegmentos() {
            List<Segment> segments = new List<Segment>();

            for (String indexNumber : this.parametros.obterIndexNumbers()) {
                Segment segment = new Segment();
                segment.ItinSegNbr = indexNumber;
                segment.Status = 'Cancelled';
                segments.add(segment);
            }

            return segments;
        }
    }

    public class SendHotelResCancelResponse implements CancelarReservaOmnibeesUseCase.ICancelarReservaOmnibeesResponse {
        public Integer Status { get; set; }
        public CancelInfoRS CancelInfoRS { get; set; }
        public WarningsType WarningsType { get; set; }

        public Integer obterStatus() {
            return this.Status;
        }

        public Decimal obterCustoDoCancelamento() {
            return this.CancelInfoRS?.CancelRules[0]?.Amount;
        }

        public String obterDescricaoDoErro() {
            return this.WarningsType?.Warnings[0]?.ShortText;
        }

        public Boolean cancelouReservaComSucesso() {
            return obterStatus() == RESERVA_CANCELADA_COM_SUCESSO && String.isBlank(obterDescricaoDoErro()); 
        }
    }

    public class CancelInfoRS {
        public List<CancelRule> CancelRules { get; set; }
    }

    public class CancelRule {
        public Decimal Amount { get; set; }
    }

    public class WarningsType {
        public List<Warning> Warnings { get; set; }
    }

    public class Warning {
        public String ShortText { get; set; }
    }

    public interface ICancelarReservaOmnibeesParametros {
        String obterNumeroDaReserva();
        Integer obterCodigoDoHotel();
        Datetime obterDataDeCheckIn();
        Datetime obterDataDeCheckOut();
        List<String> obterIndexNumbers();
    }
}