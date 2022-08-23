public class MarcarReservaOmnibeesFacade {
    private MarcarReservaOmnibeesCallout marcarReservaCallout;
    private DisponibilidadeHoteisOmnibeesCallout obterDisponibilidadeDeHoteisCallout;

    public MarcarReservaOmnibeesFacade (
        MarcarReservaOmnibeesCallout marcarReservaCallout,
        DisponibilidadeHoteisOmnibeesCallout obterDisponibilidadeDeHoteisCallout
    ) {
        this.marcarReservaCallout = marcarReservaCallout;
        this.obterDisponibilidadeDeHoteisCallout = obterDisponibilidadeDeHoteisCallout;
    }

    private DisponibilidadeHoteisOmnibeesCallout.HotelAvailResponse enviarRequisicaoDeDisponibilidadeDeHoteis (MarcarReservaOmnibeesFacadeInput entrada) {
        ObterDisponibilidadeHoteisEntrada obterDisponilidadeDeHoteisCalloutEntrada = new ObterDisponibilidadeHoteisEntrada();

        obterDisponilidadeDeHoteisCalloutEntrada.definirCodigoDoHotel(entrada.obterCodigoDoHotel());
        obterDisponilidadeDeHoteisCalloutEntrada.definirDataDeCheckIn(entrada.obterDataDeCheckIn());
        obterDisponilidadeDeHoteisCalloutEntrada.definirDataDeCheckOut(entrada.obterDataDeCheckOut());
        obterDisponilidadeDeHoteisCalloutEntrada.definirHospedesDosQuartos(entrada.obterHospedesDosQuartos());

        return obterDisponibilidadeDeHoteisCallout.obter(obterDisponilidadeDeHoteisCalloutEntrada);
    }

    public MarcarReservaOmnibeesFacadeOutput marcar (MarcarReservaOmnibeesFacadeInput entrada) {
        try {
            DisponibilidadeHoteisOmnibeesCallout.HotelAvailResponse respostaDeDisponiblidadeDeHoteis = enviarRequisicaoDeDisponibilidadeDeHoteis(entrada);

            if (respostaDeDisponiblidadeDeHoteis == null) {
                throw new MarcarReservaOmnibeesFacadeException('Não foi possível enviar a requisição de disponibilidade de hotéis');
            }

            List<OmnibeesData.RoomStay> roomStays = respostaDeDisponiblidadeDeHoteis.RoomStaysType.RoomStays;

            RoomStaysWrapper roomStaysWrapper = new RoomStaysWrapper(roomStays);

            List<MarcarReservaOmnibeesCallout.QuartoParaReserva> quartosParaReserva = new List<MarcarReservaOmnibeesCallout.QuartoParaReserva>();

            for (QuartoTarifadoOmnibees quartoTarifado : entrada.obterQuartosTarifados()) {
                Integer idDaTarifa = quartoTarifado.obterIdDaTarifa();
                Integer idDoQuarto = quartoTarifado.obterIdDoQuarto();

                OmnibeesData.RoomType roomType = roomStaysWrapper.obterRoomType(idDoQuarto);
                OmnibeesData.RatePlan ratePlan = roomStaysWrapper.obterRatePlan(idDaTarifa);
                OmnibeesData.RoomRate roomRate = roomStaysWrapper.obterRoomRate(
                    idDoQuarto, idDaTarifa
                );

                if (roomType == null || ratePlan == null || roomRate == null) {
                    throw new MarcarReservaOmnibeesFacadeException('O quarto ' + idDoQuarto + ':' + idDaTarifa + ' não está disponível.');
                }

                MarcarReservaOmnibeesCallout.QuartoParaReserva quartoParaReserva = new MarcarReservaOmnibeesCallout.QuartoParaReserva();

                quartoParaReserva.definirRatePlan(ratePlan);
                quartoParaReserva.definirRoomRate(roomRate);
                quartoParaReserva.definirRoomType(roomType);

                quartosParaReserva.add(quartoParaReserva);
            }

            Integer moeda;

            for (MarcarReservaOmnibeesCallout.QuartoParaReserva quartoParaReserva : quartosParaReserva) {
                OmnibeesData.RatePlan ratePlan = quartoParaReserva.obterRatePlan();

                if (moeda != null && moeda != ratePlan.CurrencyCode) {
                    throw new MarcarReservaOmnibeesFacadeException('Não é possível reservar dois hotéis em moedas diferentes');
                } else {
                    moeda = ratePlan.CurrencyCode;
                }
            }

            MarcarReservaOmnibeesCallout.Input marcarReservaCalloutEntrada = new MarcarReservaOmnibeesCallout.Input();

            marcarReservaCalloutEntrada.definirMoeda(moeda);
            marcarReservaCalloutEntrada.definirUniqueID(entrada.obterUniqueID());
            marcarReservaCalloutEntrada.definirQuartosParaReserva(quartosParaReserva);
            
            marcarReservaCalloutEntrada.definirCodigoDoHotel(entrada.obterCodigoDoHotel());
            marcarReservaCalloutEntrada.definirHospedesNomeadosDosQuartos(entrada.obterHospedesNomeadosDosQuartos());

            MarcarReservaOmnibeesCallout.MarcarReserveOmnibeesResponse respostaDeMarcacaoDeReserva = marcarReservaCallout.marcar(marcarReservaCalloutEntrada);

            if (respostaDeMarcacaoDeReserva == null) {
                throw new MarcarReservaOmnibeesFacadeException('Não foi possível enviar a requisição de marcação de reserva');
            }

            if (!respostaDeMarcacaoDeReserva.sucesso()) {
                throw new MarcarReservaOmnibeesFacadeException('A requisição de marcação de reserva não foi bem sucedida');
            }

            MarcarReservaOmnibeesFacadeOutput saida = new MarcarReservaOmnibeesFacadeOutput();

            saida.definirNumeroDaReserva(respostaDeMarcacaoDeReserva.obterNumeroDaReserva());

            return saida;
        } finally {
            obterDisponibilidadeDeHoteisCallout.salvarLog();
            marcarReservaCallout.salvarLog();
        }
    }

    private class RoomStaysWrapper {
        Map<Integer, OmnibeesData.RoomType> mapaDeRoomType;
        Map<Integer, OmnibeesData.RatePlan> mapaDeRatePlan;
        Map<String, OmnibeesData.RoomRate> mapaDeRoomRate;

        private RoomStaysWrapper (List<OmnibeesData.RoomStay> roomStays) {
            this.mapaDeRoomType = this.criarMapaDeRoomTypes(roomStays);
            this.mapaDeRatePlan = this.criarMapaDeRatePlans(roomStays);
            this.mapaDeRoomRate = this.criarMapaDeRoomRate(roomStays);
        }

        private Map<Integer, OmnibeesData.RoomType> criarMapaDeRoomTypes (
            List<OmnibeesData.RoomStay> roomStays
        ) {
            Map<Integer, OmnibeesData.RoomType> mapa = new Map<Integer, OmnibeesData.RoomType>();
    
            for (OmnibeesData.RoomStay roomStay : roomStays) {
                for (OmnibeesData.RoomType roomType : roomStay.RoomTypes) {
                    mapa.put(roomType.RoomID, roomType);
                }
            }
    
            return mapa;
        }
    
        private Map<Integer, OmnibeesData.RatePlan> criarMapaDeRatePlans (
            List<OmnibeesData.RoomStay> roomStays
        ) {
            Map<Integer, OmnibeesData.RatePlan> mapa = new Map<Integer, OmnibeesData.RatePlan>();
    
            for (OmnibeesData.RoomStay roomStay : roomStays) {
                for (OmnibeesData.RatePlan ratePlan : roomStay.RatePlans) {
                    mapa.put(ratePlan.RatePlanId, ratePlan);
                }
            }
    
            return mapa;
        }
    
        private Map<String, OmnibeesData.RoomRate> criarMapaDeRoomRate (
            List<OmnibeesData.RoomStay> roomStays
        ) {
            Map<String, OmnibeesData.RoomRate> mapa = new Map<String, OmnibeesData.RoomRate>();
    
            for (OmnibeesData.RoomStay roomStay : roomStays) {
                for (OmnibeesData.RoomRate roomRate : roomStay.RoomRates) {
                    Integer idDoQuarto = roomRate.RoomID;
                    Integer idDaTarifa = roomRate.RatePlanID;

                    String chaveDeRoomRate = criarChaveDeRoomRate(idDoQuarto, idDaTarifa);
    
                    mapa.put(chaveDeRoomRate, roomRate);
                }
            }
    
            return mapa;
        }
        
        private OmnibeesData.RoomType obterRoomType (Integer idDoQuarto) {
            return mapaDeRoomType.get(idDoQuarto);
        }
        
        private OmnibeesData.RatePlan obterRatePlan (Integer idDaTarifa) {
            return mapaDeRatePlan.get(idDaTarifa);
        }

        private OmnibeesData.RoomRate obterRoomRate (Integer idDoQuarto, Integer idDaTarifa) {
            String chaveDeRoomRate = criarChaveDeRoomRate(idDoQuarto, idDaTarifa);

            return mapaDeRoomRate.get(chaveDeRoomRate);
        }

        private String criarChaveDeRoomRate (Integer idDoQuarto, Integer idDaTarifa) {
            String idDoQuartoComoString = String.valueOf(idDoQuarto);
            String idDaTarifaComoString = String.valueOf(idDaTarifa);
    
            return idDoQuartoComoString + '-' + idDaTarifaComoString;
        }        
    }

    public class ObterDisponibilidadeHoteisEntrada implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao {
        private Integer codigoDoHotel;

        private Date dataDeCheckIn;
        private Date dataDeCheckOut;

        private List<HospedesOmnibees> hospedesDosQuartos;
        private List<HospedesNomeadosOmnibees> hospedesNomeadosOmnibees;

        public void definirCodigoDoHotel (Integer codigoDoHotel) {
            this.codigoDoHotel = codigoDoHotel; 
        }

        public void definirDataDeCheckIn (Date dataDeCheckIn) {
            this.dataDeCheckIn = dataDeCheckIn;
        }

        public void definirDataDeCheckOut (Date dataDeCheckOut) {
            this.dataDeCheckOut = dataDeCheckOut;
        }

        public void definirHospedesDosQuartos (List<HospedesOmnibees> hospedesDosQuartos) {
            this.hospedesDosQuartos = hospedesDosQuartos;
        }

        public void definirHospedesDosQuartos (List<HospedesNomeadosOmnibees> hospedesNomeadosOmnibees) {
            this.hospedesNomeadosOmnibees = hospedesNomeadosOmnibees;
        }

        public Integer getCodigoDaCidade () {
            return null;
        }

        public Integer getCodigoDoHotel () {
            return codigoDoHotel;
        }

        public Datetime getDataDeCheckIn () {
            return dataDeCheckIn;
        }

        public Datetime getDataDeCheckOut () {
            return dataDeCheckOut;
        }

        public List<HospedesOmnibees> getQuartos () {
            return hospedesDosQuartos;
        }
    }

    public class MarcarReservaOmnibeesFacadeInput {
        private Integer codigoDoHotel;
        private String uniqueID;

        private Date dataDeCheckIn;
        private Date dataDeCheckOut;
        
        private List<HospedesOmnibees> hospedesDosQuartos;
        private List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos;

        private List<QuartoTarifadoOmnibees> quartosTarifados;

        public void definirUniqueID (String uniqueID) {
            this.uniqueID = uniqueID;
        }

        public String obterUniqueID () {
            return this.uniqueID;
        }

        public void definirCodigoDoHotel (Integer codigoDoHotel) {
            this.codigoDoHotel = codigoDoHotel;
        }

        public void definirDataDeCheckIn (Date dataDeCheckIn) {
            this.dataDeCheckIn = dataDeCheckIn;
        }

        public void definirDataDeCheckOut (Date dataDeCheckOut) {
            this.dataDeCheckOut = dataDeCheckOut;
        }

        public void definirHospedesDosQuartos (List<HospedesOmnibees> hospedesDosQuartos) {
            this.hospedesDosQuartos = hospedesDosQuartos;
        }

        public void definirHospedesNomeadosDosQuartos (List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos) {
            this.hospedesNomeadosDosQuartos = hospedesNomeadosDosQuartos;
        }

        public void definirQuartosTarifados (List<QuartoTarifadoOmnibees> quartosTarifados) {
            this.quartosTarifados = quartosTarifados;
        }

        public Integer obterCodigoDoHotel () {
            return codigoDoHotel;
        }       

        public Date obterDataDeCheckIn () {
            return dataDeCheckIn;
        }

        public Date obterDataDeCheckOut () {
            return dataDeCheckOut;
        }

        public List<HospedesOmnibees> obterHospedesDosQuartos () {
            return hospedesDosQuartos;
        }
        
        public List<HospedesNomeadosOmnibees> obterHospedesNomeadosDosQuartos () {
            return hospedesNomeadosDosQuartos;
        }    

        public List<QuartoTarifadoOmnibees> obterQuartosTarifados () {
            return quartosTarifados;
        }
    }

    public class MarcarReservaOmnibeesFacadeOutput {
        private String numeroDaReserva;

        private void definirNumeroDaReserva (String numeroDaReserva) {
            this.numeroDaReserva = numeroDaReserva;
        }

        public String obterNumeroDaReserva () {
            return numeroDaReserva;
        }
    }

    public class MarcarReservaOmnibeesFacadeException extends Exception {}
}