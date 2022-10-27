public class MarcarReservaOmnibeesFacade {
    private MarcarReservaOmnibeesCallout marcarReservaCallout;
    private DisponibilidadeHoteisOmnibeesCallout obterDisponibilidadeDeHoteisCallout;
    private ObterReservaOmnibeesCallout obterReservaCallOut;

    public MarcarReservaOmnibeesFacade(MarcarReservaOmnibeesCallout marcarReservaCallout, DisponibilidadeHoteisOmnibeesCallout obterDisponibilidadeDeHoteisCallout)
    {
        this.marcarReservaCallout = marcarReservaCallout;
        this.obterDisponibilidadeDeHoteisCallout = obterDisponibilidadeDeHoteisCallout;
        this.obterReservaCallOut = new ObterReservaOmnibeesCallout();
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
        try {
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

            for(QuartoTarifadoOmnibees quartoTarifado : entrada.obterQuartosTarifados()) {
                Integer idDaTarifa = quartoTarifado.obterIdDaTarifa();
                Integer idDoQuarto = quartoTarifado.obterIdDoQuarto();
                Integer quantidadeQuartos = quartoTarifado.obterQuantidadeDeQuartos();

                ItemDeResgateOutput itemResgate = new ItemDeResgateOutput();
                Date menorDataCancelamento;
                OmnibeesData.RoomType roomType = roomStaysWrapper.obterRoomType(idDoQuarto);
                OmnibeesData.RatePlan ratePlan = roomStaysWrapper.obterRatePlan(idDaTarifa);
                OmnibeesData.RoomRate roomRate = roomStaysWrapper.obterRoomRate(
                    idDoQuarto, idDaTarifa, quartoTarifado.obterQuantidadeDeAdultos(), quartoTarifado.obterQuantidadeDeCriancas(),
                    quartoTarifado.obterAmountIncludingMarkup(), quartoTarifado.obterAmountIsPackage()
                );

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
                itemResgate.definirQuantidadeQuartos(quartoTarifado.obterQuantidadeDeQuartos());
                itemResgate.definirIdDoQuarto(quartoTarifado.obterIdDoQuarto());
                //DEFEITO 2431555 - Kaiser - 30/08/2022 - final

                lstItemResgate.add(itemResgate);

                dataDeCheckIn  = roomRate.EffectiveDate.dateGmt();
                dataDeCheckOut = roomRate.ExpireDate.dateGmt();

                if(cancelPenalty.isNonRefundable()) {
                    dataCancelamentoGratis = Date.today();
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

            if(!respostaDeMarcacaoDeReserva.sucesso()) {
                throw new MarcarReservaOmnibeesFacadeException('A requisição de marcação de reserva não foi bem sucedida');
            }

            MarcarReservaOmnibeesFacadeOutput saida = new MarcarReservaOmnibeesFacadeOutput();

            saida.definirNumeroDaReserva(respostaDeMarcacaoDeReserva.obterNumeroDaReserva());

            /***********************************************/
            /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
            /***********************************************/

            //DEFECT 2432863 - Daniel Fehnle 
            ObterReservaOmnibeesCallout.GetBookingsResponse obterReservaResponse = obterReservaCallOut.obter(respostaDeMarcacaoDeReserva.obterNumeroDaReserva());

            saida.definirDataCancelamentoGratis(dataCancelamentoGratis);
            saida.definirDataDeCheckIn(entrada.dataDeCheckIn);
            saida.definirDataDeCheckOut(entrada.dataDeCheckOut);
            //Fim DEFECT 2432863 - Daniel Fehnle 

            //DEFECT 2433700 - Daniel Fehnle
            Decimal fatorCambio = 1;
            
            if(moeda != null)
            {	
                fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(moeda)).Cambio__c;
            }
            Decimal valorFinal = respostaDeMarcacaoDeReserva.obterValor() * fatorCambio;
            saida.definirValor(valorFinal);
            saida.definirFatorCambio(fatorCambio);

            //Fim DEFECT 2433700 - Daniel Fehnle 

            //Alinhado com os Funcionais que este ponto ficará comentado - Daniel Fehnle 01/09/2022
            // saida.definirValorDaReserva(roomStaysWrapper.obterValorDaReserva());

            saida.definirCodigoHotel(entrada.obterCodigoDoHotel());

            saida.definirListaItemResgate(lstItemResgate);

            /***********************************************/
            /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
            /***********************************************/

            return saida;
        } finally {
            obterDisponibilidadeDeHoteisCallout.salvarLog();
            marcarReservaCallout.salvarLog();
            obterReservaCallOut.salvarLog();
        }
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
        Map<String, OmnibeesData.RoomRate> mapaDeRoomRate;
        // Decimal valorDaReserva = 0;

        private RoomStaysWrapper(List<OmnibeesData.RoomStay> roomStays) {
            this.mapaDeRoomType = this.criarMapaDeRoomTypes(roomStays);
            this.mapaDeRatePlan = this.criarMapaDeRatePlans(roomStays);
            this.mapaDeRoomRate = this.criarMapaDeRoomRate(roomStays);
            // this.valorDaReserva = this.definirValorDaReserva(roomStays);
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

        private Map<String, OmnibeesData.RoomRate> criarMapaDeRoomRate(List<OmnibeesData.RoomStay> roomStays)
        {
            Map<String, OmnibeesData.RoomRate> mapa = new Map<String, OmnibeesData.RoomRate>();

            //DEFECT 2433700: Daniel Fehnle - 05/09/2022

            // for(OmnibeesData.RoomStay roomStay : roomStays) {
            //     for(OmnibeesData.RoomRate roomRate : roomStay.RoomRates) {
            //         Integer idDoQuarto = roomRate.RoomID;
            //         Integer idDaTarifa = roomRate.RatePlanID;
            //         Integer qtdAdultos = roomRate.TPA_Extensions.OccupationFor.Adults;
            //         Integer qtdCriancas = roomRate.TPA_Extensions.OccupationFor.Childs;
            //         String chaveDeRoomRate = criarChaveDeRoomRate(idDoQuarto, idDaTarifa, qtdAdultos, qtdCriancas);

            //         mapa.put(chaveDeRoomRate, roomRate);
            //     }
            // }

            for(OmnibeesData.RoomStay roomStay : roomStays) {
                for(OmnibeesData.RoomRate roomRate : roomStay.RoomRates) {
                    // Integer idDoQuarto = roomRate.RoomID;
                    // Integer idDaTarifa = roomRate.RatePlanID;
                    // String chaveDeRoomRate = criarChaveDeRoomRate(idDoQuarto, idDaTarifa);
                    OmnibeesData.OccupationFor occupationFor = roomRate.TPA_Extensions.OccupationFor;
                    String chaveDeRoomRate = criarChaveDeRoomRate(roomRate.RoomID, roomRate.RatePlanID, occupationFor.Adults,  
                                                                  occupationFor.Childs, roomRate.getAmountIncludingMarkup(), roomRate.getAmountIsPackage());

                    if(mapa.containsKey(chaveDeRoomRate)){ 
                        OmnibeesData.RoomRate roomRateMapeado = mapa.get(chaveDeRoomRate);
                        if(roomRate.getTotalAfterTax() < roomRateMapeado.getTotalAfterTax()) {
                            mapa.put(chaveDeRoomRate, roomRate);
                        }
                    }else{
                        mapa.put(chaveDeRoomRate, roomRate);
                    }
                }
            }
            //Fim DEFECT 2433700: Daniel Fehnle - 05/09/2022

            return mapa;
        }

        private OmnibeesData.RoomType obterRoomType(Integer idDoQuarto) {
            return mapaDeRoomType.get(idDoQuarto);
        }

        private OmnibeesData.RatePlan obterRatePlan(Integer idDaTarifa) {
            return mapaDeRatePlan.get(idDaTarifa);
        }

        private OmnibeesData.RoomRate obterRoomRate(Integer idDoQuarto, Integer idDaTarifa, Integer qtdAdultos, 
                                                    Integer qtdCriancas, Boolean amountIncludingMarkup, Boolean amountIsPackage) {
            String chaveDeRoomRate = criarChaveDeRoomRate(idDoQuarto, idDaTarifa, qtdAdultos,  qtdCriancas, amountIncludingMarkup, amountIsPackage);
            system.debug('>>>>>>>> obterRoomRate chaveDeRoomRate: '+chaveDeRoomRate);

            return mapaDeRoomRate.get(chaveDeRoomRate);
        }

        // private String criarChaveDeRoomRate(Integer idDoQuarto, Integer idDaTarifa) {
        private String criarChaveDeRoomRate(Integer idDoQuarto, Integer idDaTarifa, Integer qtdAdultos, 
                                            Integer qtdCriancas, Boolean amountIncludingMarkup, Boolean amountIsPackage)
        {
            String chave1 = idDoQuarto?.format() + '-' + idDaTarifa?.format() + '-' + qtdAdultos?.format() + '-';
            String chave2 = qtdCriancas?.format() + '-' + amountIncludingMarkup + '-' + amountIsPackage;
            system.debug('>>>>>>>>>>> chaveDeRoomRate: '+(chave1 + chave2));

            return (chave1 + chave2);
        }

        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/

        // private Decimal definirValorDaReserva(List<OmnibeesData.RoomStay> roomStays){

        //     for(OmnibeesData.RoomStay roomStay : roomStays) {
        //         if(valorDaReserva == 0 || valorDaReserva > roomStay.getAmountAfterTax()){
        //             valorDaReserva = roomStay.getAmountAfterTax();
        //         }
        //     }

        //     return valorDaReserva;
        // }

        // private Decimal obterValorDaReserva() {
        //     return valorDaReserva;
        // }
        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/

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
        }

        public void definirQuartosTarifados(List<QuartoTarifadoOmnibees> quartosTarifados) {
            this.quartosTarifados = quartosTarifados;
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

        // private void definirValorDaReserva(Decimal valorDaReserva) {
        //     this.valorDaReserva = valorDaReserva;
        // }

        public Date obterDataCancelamentoGratis() {
            return dataCancelamentoGratis;
        }

        public Date obterDataDeCheckIn() {
            return dataDeCheckIn;
        }

        public Date obterDataDeCheckOut() {
            return dataDeCheckOut;
        }

        // public Decimal obterValorDaReserva() {
        //     return valorDaReserva;
        // }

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
        private Integer quantidadeQuartos;
        private Integer roomId;
        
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
		//DEFEITO 2431555 - Kaiser - 30/08/2022 - final        
    }

    /***********************************************/
    /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
    /***********************************************/

    public class MarcarReservaOmnibeesFacadeException extends Exception {}
}