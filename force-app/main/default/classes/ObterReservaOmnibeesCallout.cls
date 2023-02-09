public class ObterReservaOmnibeesCallout extends BaseCallOut implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesCallout, 
                                                                        AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesCallout {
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

        System.debug('GetBookingsResponse >>> ' + response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_OMNIBEES);
        return (GetBookingsResponse) JSON.deserialize(response.getBody(), GetBookingsResponse.class);
    }

    public void salvarLog() {
        this.log.salvar();
    }

    public Log__c obterLog()
    {
        return this.log.getLog();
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

    public class GetBookingsResponse implements CancelarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse, 
                                                AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse {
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
            if(this.RoomStayCandidate != null)
            {
                return this.RoomStayCandidate?.obterGuestCountsType();
            }
            
            return this.HotelReservationsType.HotelReservations[0].RoomStaysType.RoomStays[0].GuestCountsType;
        }

        public List<OmnibeesData.RoomRate> obterRoomRates() {
            if(this.RoomStay != null)
            {
                return this.RoomStay?.obterRoomRates();
            }

            List<OmnibeesData.RoomRate> roomRates = new List<OmnibeesData.RoomRate>();
            for(OmnibeesData.RoomStay roomStay : this.HotelReservationsType.HotelReservations[0].RoomStaysType.RoomStays) {
                for (OmnibeesData.RoomRate roomRate : roomStay.RoomRates) {
                    roomRates.add(roomRate);
                }
            }
            return roomRates;
        }

        // public String obterNomeDoHospede() {
        //     return this.ResGuest?.obterNomeDoHospede();
        // }

        public String obterTransactionIdentifier() {
            return this.TransactionIdentifier;
        }

        // Teste Gabriel
        public List<OmnibeesData.RoomStay> obterRoomStays() {
            return obterRoomStaysType().obterRoomStays();
        }
    }

    public class ObterReservaOmnibeesCalloutException extends Exception {}
}