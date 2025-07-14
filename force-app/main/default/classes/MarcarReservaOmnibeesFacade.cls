public class MarcarReservaOmnibeesFacade {

    private MarcarReservaOmnibeesCallout marcarReservaCallout;
    private DisponibilidadeHoteisOmnibeesCallout obterDisponibilidadeDeHoteisCallout;

    public MarcarReservaOmnibeesFacade(MarcarReservaOmnibeesCallout marcarReservaCallout, DisponibilidadeHoteisOmnibeesCallout obterDisponibilidadeDeHoteisCallout)
    {
        this.marcarReservaCallout = marcarReservaCallout;
        this.obterDisponibilidadeDeHoteisCallout = obterDisponibilidadeDeHoteisCallout;
    }

    private DisponibilidadeHoteisOmnibeesCallout.HotelAvailResponse enviarRequisicaoDeDisponibilidadeDeHoteis(MarcarReservaOmnibeesFacadeInput entrada) 
    {
        ObterDisponibilidadeHoteisEntrada obterDisponilidadeDeHoteisCalloutEntrada = new ObterDisponibilidadeHoteisEntrada();

        obterDisponilidadeDeHoteisCalloutEntrada.definirCodigoDoHotel(entrada.obterCodigoDoHotel());
        obterDisponilidadeDeHoteisCalloutEntrada.definirDataDeCheckIn(entrada.obterDataDeCheckIn());
        obterDisponilidadeDeHoteisCalloutEntrada.definirDataDeCheckOut(entrada.obterDataDeCheckOut());
        obterDisponilidadeDeHoteisCalloutEntrada.definirHospedesDosQuartos(entrada.obterHospedesDosQuartos());

        return obterDisponibilidadeDeHoteisCallout.obter(obterDisponilidadeDeHoteisCalloutEntrada);
    }

    public MarcarReservaOmnibeesFacadeOutput marcar(MarcarReservaOmnibeesFacadeInput entrada) {
        DisponibilidadeHoteisOmnibeesCallout.HotelAvailResponse respostaDeDisponiblidadeDeHoteis = enviarRequisicaoDeDisponibilidadeDeHoteis(entrada);
        Date dataDeCheckIn;
        Date dataDeCheckOut;
        Date dataCancelamentoGratis;
        String nomeDoQuarto;
        String descricaoDoQuarto;
        String politicaDeCancelamento;
        String regimeDeAlimentacao;

        if(respostaDeDisponiblidadeDeHoteis == null) {
            throw new MarcarReservaOmnibeesFacadeException('Não foi possível enviar a requisição de disponibilidade de hotéis');
        }

        List<OmnibeesData.RoomStay> roomStays = respostaDeDisponiblidadeDeHoteis.RoomStaysType.RoomStays;

        RoomStaysWrapper roomStaysWrapper = new RoomStaysWrapper(roomStays);

        List<MarcarReservaOmnibeesCallout.QuartoParaReserva> quartosParaReserva = new List<MarcarReservaOmnibeesCallout.QuartoParaReserva>();
        List<ItemDeResgateOutput> lstItemResgate = new List<ItemDeResgateOutput>();

        Decimal valorDaReservaDisponibilidade = 0;

        for(QuartoTarifadoOmnibees quartoTarifado : entrada.obterQuartosTarifados()) {
            Integer idDaTarifa = quartoTarifado.obterIdDaTarifa();
            Integer idDoQuarto = quartoTarifado.obterIdDoQuarto();
            Integer quantidadeQuartos = quartoTarifado.obterQuantidadeDeQuartos();
            Integer qtdAdultos = quartoTarifado.obterQuantidadeDeAdultos();
            Integer qtdCriancas = quartoTarifado.obterQuantidadeDeCriancas();
            Integer roomStayCandidateRPH = quartoTarifado.obterRoomStayCandidateRPH();

            ItemDeResgateOutput itemResgate = new ItemDeResgateOutput();
            Date menorDataCancelamento;
            OmnibeesData.RoomType roomType = roomStaysWrapper.obterRoomType(idDoQuarto);
            OmnibeesData.RatePlan ratePlan = roomStaysWrapper.obterRatePlan(idDaTarifa);
            OmnibeesData.RoomRate roomRate = roomStaysWrapper.obterRoomRateComMenorTarifa(
                idDoQuarto, idDaTarifa, qtdAdultos, qtdCriancas, roomStayCandidateRPH
            );

            Decimal fatorCambio = 1;
        
            if(ratePlan?.CurrencyCode != null) {	
                fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(ratePlan.CurrencyCode)).Cambio__c;
            }

            if (roomRate?.getTotalAfterTax() != null) {
                valorDaReservaDisponibilidade += roomRate.getTotalAfterTax() * fatorCambio;
            }

            if(roomType == null || ratePlan == null || roomRate == null) {
                throw new MarcarReservaOmnibeesFacadeException('O quarto ' + idDoQuarto + ':' + idDaTarifa + ' não está disponível.');
            }

            /***********************************************/
            /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
            /***********************************************/

            OmnibeesData.CancelPenalty cancelPenalty = ratePlan.CancelPenalties[0];
            OmnibeesData.DeadLine deadLine = cancelPenalty.DeadLine;

            itemResgate.definirNomeDoQuarto(roomType.RoomName);
            itemResgate.definirDescricaoDoQuarto(roomType.RoomDescription.Description);

            //DEFEITO 2431555 - Kaiser - 30/08/2022 - inicio
            itemResgate.definirPoliticaDeCancelamento(quartoTarifado.obterPolitica());
            itemResgate.definirRegimeDeAlimentacao(quartoTarifado.obterRegimeAlimentacao());
            itemResgate.definirExtrasIncluidos(quartoTarifado.obterExtrasIncluidos());
            itemResgate.definirQuantidadeQuartos(quartoTarifado.obterQuantidadeDeQuartos());
            itemResgate.definirIdDoQuarto(quartoTarifado.obterIdDoQuarto());
            itemResgate.definirValor(quartoTarifado.obterTotalAfterTax());
            //DEFEITO 2431555 - Kaiser - 30/08/2022 - final

            lstItemResgate.add(itemResgate);

            dataDeCheckIn  = roomRate.EffectiveDate.dateGmt();
            dataDeCheckOut = roomRate.ExpireDate.dateGmt();

            if(cancelPenalty.isNonRefundable()) {
                dataCancelamentoGratis = Date.today().addDays(-1);
            }
            else {
                menorDataCancelamento = obterMenorDataCancelamento(dataDeCheckIn, deadLine);
            }

            if(dataCancelamentoGratis == null || dataCancelamentoGratis > menorDataCancelamento) {
                dataCancelamentoGratis = menorDataCancelamento;
            }

            /***********************************************/
            /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
            /***********************************************/

            MarcarReservaOmnibeesCallout.QuartoParaReserva quartoParaReserva = new MarcarReservaOmnibeesCallout.QuartoParaReserva();

            quartoParaReserva.definirRatePlan(ratePlan);
            quartoParaReserva.definirRoomRate(roomRate);
            quartoParaReserva.definirRoomType(roomType);

            quartosParaReserva.add(quartoParaReserva);
        }

        if (entrada.obterTotalAfterTaxReserva() != valorDaReservaDisponibilidade) {             
            throw new MarcarReservaOmnibeesFacadeException(String.format('Não foi possível marcar a reserva por causa dos valores divergentes. Valor da marcação: {0} | Valor da disponibilidade: {1}', new List<String> { String.valueOf(entrada.obterTotalAfterTaxReserva()), String.valueOf(valorDaReservaDisponibilidade) }));
        }

        // adicionando trava para caso valor consumido selecionado no front seja menor que o valor retornado da disponibilidade 
        if (entrada.valorConsumidoReserva < valorDaReservaDisponibilidade) {
            throw new MarcarReservaOmnibeesFacadeException(String.format('Não foi possível marcar a reserva, pois o valor consumido da reserva é inferior ao valor da disponibilidade. Valor consumido: {0} | Valor da disponibilidade: {1}', new List<String> { String.valueOf(entrada.valorConsumidoReserva), String.valueOf(valorDaReservaDisponibilidade) }));
        }

        Integer moeda;

        for(MarcarReservaOmnibeesCallout.QuartoParaReserva quartoParaReserva : quartosParaReserva) {
            OmnibeesData.RatePlan ratePlan = quartoParaReserva.obterRatePlan();

            if(moeda != null && moeda != ratePlan.CurrencyCode) {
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

        if(respostaDeMarcacaoDeReserva == null) {
            throw new MarcarReservaOmnibeesFacadeException('Não foi possível enviar a requisição de marcação de reserva');
        }

        if(!respostaDeMarcacaoDeReserva.sucesso() && respostaDeMarcacaoDeReserva.obterNumeroDaReserva() == null) {
            throw new MarcarReservaOmnibeesFacadeException('A requisição de marcação de reserva não foi bem sucedida');
        }

        MarcarReservaOmnibeesFacadeOutput saida = new MarcarReservaOmnibeesFacadeOutput();

        saida.definirNumeroDaReserva(respostaDeMarcacaoDeReserva.obterNumeroDaReserva());
        saida.definirDataCancelamentoGratis(dataCancelamentoGratis);
        saida.definirDataDeCheckIn(entrada.dataDeCheckIn);
        saida.definirDataDeCheckOut(entrada.dataDeCheckOut);
        saida.atualizarListaItemResgate(lstItemResgate, respostaDeMarcacaoDeReserva.HotelReservationsType.HotelReservations[0].RoomStaysType.RoomStays);
        

        Decimal fatorCambio = 1;
        
        if(moeda != null) {	
            fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(moeda)).Cambio__c;
        }

        Decimal valorFinal = respostaDeMarcacaoDeReserva.obterValor() * fatorCambio;
        saida.definirValor(valorFinal);
        saida.definirFatorCambio(fatorCambio);
        saida.definirCodigoHotel(entrada.obterCodigoDoHotel());
        saida.definirListaItemResgate(lstItemResgate);

        return saida;
    }
    
    private Date obterMenorDataCancelamento(Date dataDeCheckIn, OmnibeesData.DeadLine deadLine) {
        Date menorDataCancelamento;
        
        if(deadLine.possuiDataLimiteCancelamento() && deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
			menorDataCancelamento = calcularMenorDataParaCancelamento(dataDeCheckIn, deadLine);
        }
        else if(deadLine.possuiDataLimiteCancelamento() && !deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
            menorDataCancelamento = deadLine.dataLimiteCancelamento();
        }
        else if(!deadLine.possuiDataLimiteCancelamento() && deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
            menorDataCancelamento = dataDeCheckIn.addDays(-(deadLine.limiteDiasParaCancelamentoAntesCheckin()));
        }
        else if(!deadLine.possuiDataLimiteCancelamento() && !deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
            menorDataCancelamento = dataDeCheckIn.addDays(-1);
        }
        
        if(menorDataCancelamento == dataDeCheckIn) {
            menorDataCancelamento = dataDeCheckIn.addDays(-1);
        }
        
        return menorDataCancelamento;
    }

    private Date calcularMenorDataParaCancelamento(Date dataDeCheckIn, OmnibeesData.DeadLine deadLine) {
        Date menorDataCancelamento;
        
        Date dataLimiteCancelamento = deadLine.dataLimiteCancelamento();
                    
        Integer quantidadeDias = deadLine.limiteDiasParaCancelamentoAntesCheckin();
        Date dataLimiteCancelamentoAntesCheckin = dataDeCheckIn.addDays(-(quantidadeDias));
        
        if(Date.today().daysBetween(dataLimiteCancelamento) < Date.today().daysBetween(dataLimiteCancelamentoAntesCheckin)){
            menorDataCancelamento = dataLimiteCancelamento;
        }else{
            menorDataCancelamento = dataLimiteCancelamentoAntesCheckin;
        }
        return menorDataCancelamento;
    }
    
    private class RoomStaysWrapper {
        Map<Integer, OmnibeesData.RoomType> mapaDeRoomType;
        Map<Integer, OmnibeesData.RatePlan> mapaDeRatePlan;
        List<OmnibeesData.RoomRate> roomRates;

        private RoomStaysWrapper(List<OmnibeesData.RoomStay> roomStays) {
            this.mapaDeRoomType = this.criarMapaDeRoomTypes(roomStays);
            this.mapaDeRatePlan = this.criarMapaDeRatePlans(roomStays);
            this.roomRates = criarRoomRates(roomStays);
        }

        private Map<Integer, OmnibeesData.RoomType> criarMapaDeRoomTypes(
            List<OmnibeesData.RoomStay> roomStays
       ){
            Map<Integer, OmnibeesData.RoomType> mapa = new Map<Integer, OmnibeesData.RoomType>();

            for(OmnibeesData.RoomStay roomStay : roomStays) {
                for(OmnibeesData.RoomType roomType : roomStay.RoomTypes) {
                    mapa.put(roomType.RoomID, roomType);
                }
            }
    
            return mapa;
        }

        private Map<Integer, OmnibeesData.RatePlan> criarMapaDeRatePlans(
            List<OmnibeesData.RoomStay> roomStays
       ){
            Map<Integer, OmnibeesData.RatePlan> mapa = new Map<Integer, OmnibeesData.RatePlan>();

            for(OmnibeesData.RoomStay roomStay : roomStays) {
                for(OmnibeesData.RatePlan ratePlan : roomStay.RatePlans) {
                    mapa.put(ratePlan.RatePlanId, ratePlan);
                }
            }

            return mapa;
        }

        private List<OmnibeesData.RoomRate> criarRoomRates(List<OmnibeesData.RoomStay> roomStays) {
            List<OmnibeesData.RoomRate> roomRates = new List<OmnibeesData.RoomRate>();
            for(OmnibeesData.RoomStay roomStay : roomStays) {
                roomRates.addAll(roomStay.RoomRates);
            }
            return roomRates;
        }

        private OmnibeesData.RoomType obterRoomType(Integer idDoQuarto) {
            return mapaDeRoomType.get(idDoQuarto);
        }

        private OmnibeesData.RatePlan obterRatePlan(Integer idDaTarifa) {
            return mapaDeRatePlan.get(idDaTarifa);
        }

        private OmnibeesData.RoomRate obterRoomRateComMenorTarifa(Integer idDoQuarto, Integer idDaTarifa, Integer qtdAdultos, Integer qtdCriancas, Integer roomStayCandidateRPH) {
            OmnibeesData.RoomRate roomRateCorreto;

            for(OmnibeesData.RoomRate roomRate : this.roomRates) {
                if(atendeuRequisitos(roomRate, idDoQuarto, idDaTarifa, qtdAdultos, qtdCriancas, roomStayCandidateRPH)) {
                    if(roomRateCorreto == null) {
                        roomRateCorreto = roomRate;
                    }
                    else {
                        if(roomRate.getTotalAfterTax() < roomRateCorreto.getTotalAfterTax()) {
                            roomRateCorreto = roomRate;
                        }
                    }
                }
            }

            return roomRateCorreto;
        }

        private Boolean atendeuRequisitos(OmnibeesData.RoomRate roomRate, Integer idDoQuarto, Integer idDaTarifa, Integer qtdAdultos, Integer qtdCriancas, Integer roomStayCandidateRPH) {
            return 
            roomRate.obterRoomId() == idDoQuarto 
            && 
            roomRate.obterRatePlanId() == idDaTarifa 
            && 
            roomRate.obterNumeroAdultos() == qtdAdultos 
            && 
            roomRate.obterNumeroCriancas() == qtdCriancas
            &&
            roomRate.obterRoomStayCandidateRPH() == roomStayCandidateRPH;
        }
    }

    public class ObterDisponibilidadeHoteisEntrada implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao
    {
        private Integer codigoDoHotel;
        private Boolean temPlanoDuplo;
        private Boolean isModify;

        private String numeroDaReserva;
        private String numeroDoQuarto;

        private Date dataDeCheckIn;
        private Date dataDeCheckOut;

        private List<HospedesOmnibees> hospedesDosQuartos;
        private List<HospedesNomeadosOmnibees> hospedesNomeadosOmnibees;

        public void definirCodigoDoHotel(Integer codigoDoHotel) {
            this.codigoDoHotel = codigoDoHotel; 
        }

        public void definirDataDeCheckIn(Date dataDeCheckIn) {
            this.dataDeCheckIn = dataDeCheckIn;
        }

        public void definirDataDeCheckOut(Date dataDeCheckOut) {
            this.dataDeCheckOut = dataDeCheckOut;
        }

        public void definirHospedesDosQuartos(List<HospedesOmnibees> hospedesDosQuartos) {
            this.hospedesDosQuartos = hospedesDosQuartos;
        }

        public void definirHospedesDosQuartos(List<HospedesNomeadosOmnibees> hospedesNomeadosOmnibees) {
            this.hospedesNomeadosOmnibees = hospedesNomeadosOmnibees;
        }

        public Integer getCodigoDaCidade(){
            return null;
        }

        public Integer getCodigoDoHotel(){
            return codigoDoHotel;
        }

        public Date getDataDeCheckIn(){
            return dataDeCheckIn;
        }

        public Date getDataDeCheckOut(){
            return dataDeCheckOut;
        }

        public List<HospedesOmnibees> getQuartos(){
            return hospedesDosQuartos;
        }

        public Boolean getTemPlanoDuplo(){
            return temPlanoDuplo;
        }

        public Boolean getIsModify(){
            return isModify;
        }

        public String getNumeroDaReserva(){
            return numeroDaReserva;
        }

        public String getNumeroDoQuarto(){
            return numeroDoQuarto;
        }

        public Integer getNumeroDaPagina() {
            return null; //Informação irrelevante para o processo de marcação de reserva
        }

        public String getIdentificadorDaResposta() {
            return null; //Informação irrelevante para o processo de marcação de reserva
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel> getAmenidadesDoHotel() {
            return null; //Informação irrelevante para o processo de marcação de reserva
        }

        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto> getAmenidadesDosQuartos() {
            return null; //Informação irrelevante para o processo de marcação de reserva
        }

        public List<Integer> getRegimesDeAlimentacao() {
            return null; //Informação irrelevante para o processo de marcação de reserva
        }

        public List<HospedesNomeadosOmnibees> obterHospedesNomeados() {
            return this.hospedesNomeadosOmnibees;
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
        private Decimal valorConsumidoReserva;

        public void definirUniqueID (String uniqueID) {
            this.uniqueID = uniqueID;
        }

        public String obterUniqueID () {
            return this.uniqueID;
        }

        public void definirCodigoDoHotel(Integer codigoDoHotel) {
            this.codigoDoHotel = codigoDoHotel;
        }

        public void definirDataDeCheckIn(Date dataDeCheckIn) {
            this.dataDeCheckIn = dataDeCheckIn;
        }

        public void definirDataDeCheckOut(Date dataDeCheckOut) {
            this.dataDeCheckOut = dataDeCheckOut;
        }

        public void definirHospedesDosQuartos(List<HospedesOmnibees> hospedesDosQuartos) {
            this.hospedesDosQuartos = hospedesDosQuartos;
        }

        public void definirHospedesNomeadosDosQuartos(List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos) {
            this.hospedesNomeadosDosQuartos = hospedesNomeadosDosQuartos;

            this.hospedesDosQuartos = new List<HospedesOmnibees>();
            for (HospedesNomeadosOmnibees hospedeNomeado : hospedesNomeadosDosQuartos) {
                HospedesOmnibees hospedeOmnibees = new HospedesOmnibees();
                hospedeOmnibees.definirAdultos(hospedeNomeado.adultos.size());

                List<CriancaOmnibees> listaCriancas = new List<CriancaOmnibees>();
                for (CriancaNomeadaOmnibees criancaNomeadaOmnibees : hospedeNomeado.obterCriancas()) {
                    CriancaOmnibees criancaOmnibees = new CriancaOmnibees();
                    criancaOmnibees.definirIdade(criancaNomeadaOmnibees.obterIdade());
                    listaCriancas.add(criancaOmnibees);
                }

                hospedeOmnibees.definirCriancas(listaCriancas);
                this.hospedesDosQuartos.add(hospedeOmnibees);
            }
        }

        public void definirQuartosTarifados(List<QuartoTarifadoOmnibees> quartosTarifados) {
            this.quartosTarifados = quartosTarifados;
        }

        public void definirValorConsumidoReserva(Decimal valorConsumidoReserva) {
            this.valorConsumidoReserva = valorConsumidoReserva;
        }

        public Integer obterCodigoDoHotel(){
            return codigoDoHotel;
        }

        public Date obterDataDeCheckIn(){
            return dataDeCheckIn;
        }

        public Date obterDataDeCheckOut(){
            return dataDeCheckOut;
        }

        public List<HospedesOmnibees> obterHospedesDosQuartos(){
            return hospedesDosQuartos;
        }

        public List<HospedesNomeadosOmnibees> obterHospedesNomeadosDosQuartos(){
            return hospedesNomeadosDosQuartos;
        }

        public List<QuartoTarifadoOmnibees> obterQuartosTarifados(){
            return quartosTarifados;
        }

        public Decimal obterTotalAfterTaxReserva() {
            Decimal valorTotal = 0;
            for (QuartoTarifadoOmnibees qt : this.quartosTarifados) {
                valorTotal += qt.obterTotalAfterTax() == null ? 0 : qt.obterTotalAfterTax();
            }
            return valorTotal;
        }
    }

    public class MarcarReservaOmnibeesFacadeOutput {
        private String numeroDaReserva;
        private Decimal fatorCambio;

        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/

        //Resgate
        private Date dataCancelamentoGratis;
        private Date dataDeCheckIn;
        private Date dataDeCheckOut;
        private Decimal valor;
        private Decimal valorDaReserva;
        private Integer codigoHotel;

        //Item do Resgate
        private List<ItemDeResgateOutput> listaItemResgate;

        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/

        // método para atualizar o IndexNumber e o Valor convertido com base na resposta da marcação da reserva
        private void atualizarListaItemResgate(List<ItemDeResgateOutput> listaItemResgate, List<OmnibeesData.RoomStay> roomStays) {
            System.debug('MarcarReservaOmnibeesFacade atualizarListaItemResgate listaItemResgate --> ' + listaItemResgate);
            System.debug('MarcarReservaOmnibeesFacade atualizarListaItemResgate roomStays --> ' + roomStays);

            try {
                for (Integer indice = 0; indice < listaItemResgate.size(); indice++) {

                System.debug('MarcarReservaOmnibeesFacade atualizarListaItemResgate FOR --> ' + indice);
                System.debug('MarcarReservaOmnibeesFacade atualizarListaItemResgate FOR roomStays[indice] --> ' + roomStays[indice]);
                System.debug('MarcarReservaOmnibeesFacade atualizarListaItemResgate FOR roomStays[indice].RoomRates[0] --> ' + roomStays[indice].RoomRates[0]);

                listaItemResgate[indice].definirIndexNumber(roomStays[indice].obterIndexNumber());
                listaItemResgate[indice].definirValorConvertido(roomStays[indice].RoomRates[0].Total.obterValorConvertido());
            }
            } catch (Exception ex) {
                System.debug('MarcarReservaOmnibeesFacade atualizarListaItemResgate Exception --> ' + ex.getMessage());
            }
            
        }

        private void definirListaItemResgate(List<ItemDeResgateOutput> listaItemResgate) {
            this.listaItemResgate = listaItemResgate;
        }

        private void definirCodigoHotel(Integer codigoHotel) {
            this.codigoHotel = codigoHotel;
        }

        public List<ItemDeResgateOutput> obterListaItemResgate() {
            return listaItemResgate;
        }

        private void definirNumeroDaReserva(String numeroDaReserva) {
            this.numeroDaReserva = numeroDaReserva;
        }

        public String obterNumeroDaReserva() {
            return numeroDaReserva;
        }

        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/

        private void definirDataCancelamentoGratis(Date dataCancelamentoGratis) {
            this.dataCancelamentoGratis = dataCancelamentoGratis;
            //this.dataCancelamentoGratis = date.newInstance(1988, 12, 17);
        }

        private void definirDataDeCheckIn(Date dataDeCheckIn) {
            this.dataDeCheckIn = dataDeCheckIn;
        }

        private void definirDataDeCheckOut(Date dataDeCheckOut) {
            this.dataDeCheckOut = dataDeCheckOut;
        }

        private void definirValor(Decimal valor) {
            this.valor = valor;
        }

        private void definirFatorCambio(Decimal fatorCambio) {
            this.fatorCambio = fatorCambio;
        }

        public Date obterDataCancelamentoGratis() {
            return dataCancelamentoGratis;
        }

        public Date obterDataDeCheckIn() {
            return dataDeCheckIn;
        }

        public Date obterDataDeCheckOut() {
            return dataDeCheckOut;
        }

        public Decimal obterValor() {
            return valor;
        }

        public Decimal obterFatorCambio() {
            return fatorCambio;
        }        

        public Integer obterCodigoHotel() {
            return codigoHotel;
        }

        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/            
    }

    /***********************************************/
    /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
    /***********************************************/    

    public class ItemDeResgateOutput
    {
        private String nomeDoQuarto;
        private String descricaoDoQuarto;
        private String politicaDeCancelamento;
        private String regimeDeAlimentacao;
        private String extrasIncluidos;
        private Integer quantidadeQuartos;
        private Integer roomId;
        private Decimal valor;
        private String indexNumber;
        private Decimal valorConvertido;
        
        private void definirQuantidadeQuartos(Integer quantidadeQuartos) {
            this.quantidadeQuartos = quantidadeQuartos;
        }
        
        private void definirIdDoQuarto (Integer roomId) {
            this.roomId = roomId;
        }

        private void definirNomeDoQuarto(String nomeDoQuarto) {
            this.nomeDoQuarto = nomeDoQuarto;
        }
        
        private void definirDescricaoDoQuarto(String descricaoDoQuarto) {
            this.descricaoDoQuarto = descricaoDoQuarto;
        }
		//DEFEITO 2431555 - Kaiser - 30/08/2022 - inicio
        private void definirPoliticaDeCancelamento(String politicaDeCancelamento) {
            this.politicaDeCancelamento = politicaDeCancelamento;
        }

        private void definirRegimeDeAlimentacao(String regimeDeAlimentacao) {
            this.regimeDeAlimentacao = regimeDeAlimentacao;
        } 
        
        private void definirExtrasIncluidos(String extrasIncluidos) {
            this.extrasIncluidos = extrasIncluidos;
        }

        private void definirIndexNumber(String indexNumber) {
            System.debug('MarcarReservaOmnibeesFacade definirIndexNumber indexNumber --> ' + indexNumber);
            System.debug('MarcarReservaOmnibeesFacade definirIndexNumber THIS.indexNumber --> ' + this.indexNumber);
            this.indexNumber = indexNumber;
            System.debug('MarcarReservaOmnibeesFacade definirIndexNumber THIS.indexNumber 2 --> ' + this.indexNumber);
        }

        private void definirValorConvertido(Decimal valorConvertido) {
            this.valorConvertido = valorConvertido;
        }

        private void definirValor(Decimal valor) {
            this.valor = valor;
        }
		//DEFEITO 2431555 - Kaiser - 30/08/2022 - final

        public String obterNomeDoQuarto(){
            return nomeDoQuarto;
        }
        
        public Integer obterQuantidadeQuartos(){
            return quantidadeQuartos;
        }
        
        public Integer obterIdDoQuarto(){
            return roomId;
        }
        
        public String obterDescricaoDoQuarto(){
            return descricaoDoQuarto;
        }
		//DEFEITO 2431555 - Kaiser - 30/08/2022 - inicio
        public String obterPoliticaDeCancelamento(){
            return politicaDeCancelamento;
        }

        public String obterRegimeDeAlimentacao(){
            return regimeDeAlimentacao;
        }     

        public String obterExtrasIncluidos() {
            return extrasIncluidos;
        }

        public String obterIndexNumber() {
            System.debug('MarcarReservaOmnibeesFacade obterIndexNumber indexNumber --> ' + indexNumber);
            return indexNumber;
        }

        public Decimal obterValorConvertido() {
            return valorConvertido;
        }

        public Decimal obterValor() {
            return valor;
        }
		//DEFEITO 2431555 - Kaiser - 30/08/2022 - final        
    }

    /***********************************************/
    /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
    /***********************************************/

    public class MarcarReservaOmnibeesFacadeException extends Exception {}
}