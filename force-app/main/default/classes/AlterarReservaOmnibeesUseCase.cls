/**
 * @Author: Daniel Fehnle
 * @Descrição: Classe responsável pelas ações relacionadas com as regras de negócio
 *            (US 2432218 - Omnibees - Alteração de reservas)
 * @Data: 31/08/2022
 */
public class AlterarReservaOmnibeesUseCase
{
    private IDisponibilidadeAlteracaoOmnibeesCallOut disponibilidadeCallOut;
    private IObterReservaOmnibeesCallout obterReservaCallOut;
    private IAlterarReservaOmnibeesCallout alterarReservaCallOut;
    HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesCallOut horariosDeHoteisCallout;

    public AlterarReservaOmnibeesUseCase ( 
        IDisponibilidadeAlteracaoOmnibeesCallOut disponibilidadeCallOut,
        IObterReservaOmnibeesCallout obterReservaCallOut,
        IAlterarReservaOmnibeesCallout alterarReservaCallOut,
        HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesCallOut horariosDeHoteisCallout
    ) {
        this.disponibilidadeCallOut = disponibilidadeCallOut;
        this.obterReservaCallOut = obterReservaCallOut;
        this.alterarReservaCallOut = alterarReservaCallOut;
        this.horariosDeHoteisCallout = horariosDeHoteisCallout;
    }

    public Output alteracaoDisponivel(Entrada entrada)
    {
        Output output = new Output();
        try{
            //1. Consultar GetBookings para recuperar o valor do elemento TransactionIdentifier
            output.obterReservaResponse = this.obterReservaCallOut.obter(entrada.numeroDaReserva);

            //2. Consultar GetHotelAvail. Caso sejam retornados elementos de RoomRate, a alteração é válida. Caso contrário, a alteração é inválida.
            output.disponibilidadeResponse = obterDisponibilidade(entrada);

            if(!output.disponibilidadeResponse.podeAlterarReserva())
            {
                output.msgErro = Label.msgAlterarReservaQuartoIndisponivel;
            }

        }catch(Exception ex)
        {
            System.debug('Exception : ' + ex.getMessage() + ' - ' + ex.getStackTraceString());
            output.msgErro = ex.getMessage();
        }

        return output;
    }

    public IObterReservaOmnibeesResponse obterReserva(Entrada entrada) {
        // Consultar GetBookings para recuperar os roomStays
        return this.obterReservaCallOut.obter(entrada.numeroDaReserva);
    }

    public AlterarReservaOmnibeesCallout.Entrada iniciarAlteracao (
        Entrada entrada,
        AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse,
        List<OmnibeesData.RoomRate> novosRoomRates
    ) {
        AlterarReservaOmnibeesCallout.Entrada entradaAlterarReserva = new AlterarReservaOmnibeesCallout.Entrada();
        try{
            //3. SendHotelResModify para iniciar o processo de alteração de reserva
            entradaAlterarReserva = requestToInitiate(entrada, obterReservaResponse, novosRoomRates);
            IAlterarReservaOmnibeesResponse iniciarAlteracao = this.alterarReservaCallOut.executar(entradaAlterarReserva, 'Initiate');
            entradaAlterarReserva.valorTotalReservaAposTaxas = iniciarAlteracao.obterValorTotalReservaAposTaxas();
            //Se “Success”: {}, “WarningsType”: null, “ErrorsType”: null e “ResResponseType”: “Pending”, a chamada foi bem sucedida.
            //Se “Success”: null, “WarningsType” e “ErrorsType” diferentes de null e “ResResponseType” diferente de “Pending”, a chamada foi malsucedida.
            if(!iniciarAlteracao.alteracaoConcluidaComSucesso(false))
            {
                throw new AlterarReservaOmnibeesUseCaseException(Label.msgFalhaInicioAlteracaoDeReserva);
            }

            if(obterReservaResponse.obterValorAposTaxas() != iniciarAlteracao.obterValorAposTaxas() && !entrada.alterarDatas)
            {
                throw new AlterarReservaOmnibeesUseCaseException(Label.msgValoresAposTaxasDiferentes);
            }

            entradaAlterarReserva.dataCancelamentoGratis = obterMenorDataCancelamento(entrada.dataDeCheckIn, iniciarAlteracao.obterTodosRatePlans());

        }catch(Exception ex)
        {
            System.debug('Exception : ' + ex.getMessage() + ' - ' + ex.getStackTraceString());
            throw ex;
        }

        return entradaAlterarReserva;
    }

    public HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesResponse obterHorariosDeCheckInEChekout(Integer codigoDoHotel) {
        return this.horariosDeHoteisCallout.pesquisarPorCodigoDoHotel(codigoDoHotel);
    }

    private Date obterMenorDataCancelamento(Date dataDeCheckIn,  List<OmnibeesData.RatePlan> ratePlans) {
        Date menorDataCancelamento;

        for(OmnibeesData.RatePlan ratePlan : ratePlans) {
            for(OmnibeesData.CancelPenalty cancelPenalty : ratePlan.obterPoliticasDeCancelamento()) {
                Date dataCalculada;
                if(cancelPenalty.isNonRefundable()) {
                    dataCalculada = Date.today().addDays(-1);
                } else {
                    OmnibeesData.DeadLine deadLine = cancelPenalty.DeadLine;

                    if(deadLine.possuiDataLimiteCancelamento()) {
                        dataCalculada = deadLine.obterAbsoluteDeadline();
                    } else {
                        if(deadLine.possuiLimiteDiasParaCancelamentoAntesCheckin()) {
                            dataCalculada =  dataDeCheckIn.addDays(- deadLine.limiteDiasParaCancelamentoAntesCheckin()) ;
                        }else{
                            dataCalculada =  dataDeCheckIn.addDays(-1) ;
                        }
                    }
                }
                
                if(menorDataCancelamento == null){
                    menorDataCancelamento = dataCalculada;
                }else {
                    if(dataCalculada < menorDataCancelamento) {
                        menorDataCancelamento = dataCalculada;
                    }
                }
            }
        }

        return menorDataCancelamento;
    }

    public void confirmarOuCancelarAlteracao(AlterarReservaOmnibeesCallout.Entrada entradaAlterarReserva, Boolean confirmar)
    {
        String resStatus = 'Commit';
        if(!confirmar)
        {
            resStatus = 'Ignore';
        }

        //4. SendHotelResModify para finalizar ou cancelar o processo de alteração de reserva.
        IAlterarReservaOmnibeesResponse confirmarAlteracao = this.alterarReservaCallOut.executar(entradaAlterarReserva, resStatus);

        //Se “Success”: {}, “WarningsType”: null, “ErrorsType”: null e “ResResponseType”: “Committed” ou "Ignore", a chamada foi bem sucedida.
        //Se “Success”: null, “WarningsType” e “ErrorsType” diferentes de null e “ResResponseType” diferente de “Committed” ou "Ignore", a chamada foi malsucedida.
        if(!confirmarAlteracao.alteracaoConcluidaComSucesso(true))
        {
            throw new AlterarReservaOmnibeesUseCaseException(Label.msgFalhaFimAlteracaoDeReserva);
        }
    }

    public IDisponibilidadeAlteracaoOmnibeesResponse obterDisponibilidade(Entrada entrada)
    {
        //2. Consultar GetHotelAvail. Caso sejam retornados elementos de RoomRate, a alteração é válida. Caso contrário, a alteração é inválida.
        ObterDisponibilidadeHoteisEntrada dispEntrada = new ObterDisponibilidadeHoteisEntrada();
        //dispEntrada.definirIsModify(true);
        dispEntrada.definirCodigoDoHotel(entrada.codigoDoHotel);
        dispEntrada.definirDataDeCheckIn(entrada.dataDeCheckIn);
        dispEntrada.definirDataDeCheckOut(entrada.dataDeCheckOut);
        dispEntrada.definirHospedesDosQuartos(entrada.hospedesDosQuartos);
        dispEntrada.definirNumeroDaReserva(entrada.numeroDaReserva);
        dispEntrada.definirNumeroDoQuarto(entrada.numeroDoQuarto);
        dispEntrada.definirHospedesNomeadosDosQuartos(entrada.hospedesNomeados);

        IDisponibilidadeAlteracaoOmnibeesResponse disponibilidadeResponse = this.disponibilidadeCallOut.obter(dispEntrada);

        if(!disponibilidadeResponse.podeAlterarReserva()) {
            throw new AlterarReservaOmnibeesUseCaseException(Label.msgSemDispDeAlterarReserva);
        }

        return disponibilidadeResponse;
    }

    private AlterarReservaOmnibeesCallout.Entrada requestToInitiate (
        Entrada entrada, 
        IObterReservaOmnibeesResponse obterReservaResponse,
        List<OmnibeesData.RoomRate> novosRoomRates
        ) {
        AlterarReservaOmnibeesCallout.Entrada entradaCallout = new AlterarReservaOmnibeesCallout.Entrada();
        entradaCallout.codigoDoHotel = entrada.codigoDoHotel;
        entradaCallout.numeroDaReserva = entrada.numeroDaReserva;
        entradaCallout.transactionIdentifier = obterReservaResponse.obterTransactionIdentifier();

        if(entrada.alterarDatas) {
            entradaCallout.resGuests = obterReservaResponse.obterHospedesNomeados();
            entradaCallout.roomStays = montarRoomStaysComNovasDatas(obterReservaResponse, novosRoomRates);
        }
        else {
            entradaCallout.resGuests = montarResGuestsComNovosNomes (
                obterReservaResponse.obterHospedesNomeados(),
                entrada.nomesAlterados
            );
            List<OmnibeesData.RoomStay> roomStays = preencherIdadeDasCriancas(obterReservaResponse.obterRoomStays(), entradaCallout.resGuests);
            entradaCallout.roomStays = roomStays;
        }

        return entradaCallout;
    }

    private List<OmnibeesData.ResGuest> montarResGuestsComNovosNomes (
        List<OmnibeesData.ResGuest> resGuests,
        Map<String,String> nomesAlterados
    ) {
        List<OmnibeesData.ResGuest> novosResGuests = new List<OmnibeesData.ResGuest>();

        for(OmnibeesData.ResGuest resGuest : resGuests) {
            String nomeDoHospedeNaReserva = resGuest.obterNomeDoHospede().trim();

            if(nomesAlterados.containsKey(nomeDoHospedeNaReserva)) {
                resGuest.Profiles.ProfileInfos.get(0).Profile.Customer.PersonName.setGivenName(nomesAlterados.get(nomeDoHospedeNaReserva));
            }
            novosResGuests.add(resGuest);
        }
        return novosResGuests;
    }

    private List<OmnibeesData.RoomStay> montarRoomStaysComNovasDatas (
        IObterReservaOmnibeesResponse obterReservaResponse,
        List<OmnibeesData.RoomRate> novosRoomRates
    ) {
        List<OmnibeesData.RoomStay> roomStaysReturn = new List<OmnibeesData.RoomStay>();

        for(OmnibeesData.RoomStay roomStay : obterReservaResponse.obterRoomStays()) {
            OmnibeesData.RoomRate roomRate  = roomStay.obterRoomRates().get(0);
            roomStay.RoomRates = new List<OmnibeesData.RoomRate>{obterNovoRoomRate(roomRate, novosRoomRates)};

            roomStaysReturn.add(roomStay);
        }

        return preencherIdadeDasCriancas(roomStaysReturn, obterReservaResponse.obterHospedesNomeados());
    }

    private OmnibeesData.RoomRate obterNovoRoomRate(OmnibeesData.RoomRate roomRateAntigo, List<OmnibeesData.RoomRate> novosRoomRates) {
        for(OmnibeesData.RoomRate novoRoomRate : novosRoomRates) {
            if(atendeuRequisitos(roomRateAntigo, novoRoomRate)) {
                return novoRoomRate;
            }
        }
        return null;
    }

    private Boolean atendeuRequisitos(OmnibeesData.RoomRate roomRateAntigo, OmnibeesData.RoomRate novoRoomRate) {
        return 
        roomRateAntigo.obterRoomId() == novoRoomRate.obterRoomId()
        && 
        roomRateAntigo.obterRatePlanId() == novoRoomRate.obterRatePlanId();
    }

    private List<OmnibeesData.RoomStay> preencherIdadeDasCriancas(List<OmnibeesData.RoomStay> roomStays, List<OmnibeesData.ResGuest> resGuests) {
        // A idade das crianças pode chegar nula na estrutura de GuestCounts da API GetBookings,
        // então, busco na lista de ResGuests a criança correspondente e preencho a idade
        for(OmnibeesData.RoomStay roomStay : roomStays) {
            for(OmnibeesData.GuestCount guestCount : roomStay.GuestCountsType.GuestCounts) {
                encontrarHospedeCorrespondente(resGuests, guestCount);
            }
        }
        return roomStays;
    }

    private void encontrarHospedeCorrespondente(List<OmnibeesData.ResGuest> resGuests, OmnibeesData.GuestCount guestCount) {
        for(OmnibeesData.ResGuest resGuest : resGuests) {
            if(idadeDaCriancaNula(guestCount, resGuest)) {
                guestCount.Age = resGuest.Age;
                break;
            }
        }
    }

    private Boolean idadeDaCriancaNula(OmnibeesData.GuestCount guestCount, OmnibeesData.ResGuest resGuest) {
        return 
        guestCount.AgeQualifyCode == OmnibeesData.AGE_QUALIFY_CODE_CHILD 
        && 
        guestCount.Age == null
        &&
        resGuest.AgeQualifyingCode == OmnibeesData.AGE_QUALIFY_CODE_CHILD
        && 
        guestCount.ResGuestRPH[0] == resGuest.ResGuestRPH;
    }

    public interface IDisponibilidadeAlteracaoOmnibeesCallOut
    {
        IDisponibilidadeAlteracaoOmnibeesResponse obter(ObterDisponibilidadeHoteisEntrada requisicao);
    }

    public interface IDisponibilidadeAlteracaoOmnibeesResponse
    {
        Boolean podeAlterarReserva();
        List<OmnibeesData.RoomStay> obterEstadiaEmQuartos();
    }

    public interface IObterReservaOmnibeesCallout
    {
        IObterReservaOmnibeesResponse obter(String numeroDaReserva);
    }

    public interface IObterReservaOmnibeesResponse
    {
        List<OmnibeesData.ResGuest> obterHospedesNomeados();
        List<OmnibeesData.RoomRate> obterRoomRates();
        List<OmnibeesData.RoomStay> obterRoomStays(); 
        String obterTransactionIdentifier();
        Decimal obterValorAposTaxas();
    }

    public interface IAlterarReservaOmnibeesCallout
    {
        IAlterarReservaOmnibeesResponse executar(AlterarReservaOmnibeesCallout.Entrada entrada, String resStatus);
    }

    public interface IAlterarReservaOmnibeesResponse
    {
        Decimal obterValorAposTaxas();
        Decimal obterValorTotalReservaAposTaxas();
        Boolean alteracaoConcluidaComSucesso(Boolean finalStep);
        List<OmnibeesData.RatePlan> obterTodosRatePlans();
        OmnibeesData.RatePlan obterRatePlan();
    }

    public class Entrada
    {
        public Boolean alterarDatas                             {get; set;}
        public Integer codigoDoHotel                            {get; set;}
        public Date dataDeCheckIn                               {get; set;}
        public Date dataDeCheckOut                              {get; set;}
        public String numeroDaReserva                           {get; set;}
        public String numeroDoQuarto                            {get; set;}
        public List<HospedesNomeadosOmnibees> hospedesNomeados  {get; set;}
        public List<HospedesOmnibees> hospedesDosQuartos        {get; set;}
        public Map<String,String> nomesAlterados                {get; set;}

        public Entrada()
        {
            this.alterarDatas = false;
        }
    }

    public class Output
    {
        public String msgErro                                                       {get; set;}
        public IObterReservaOmnibeesResponse obterReservaResponse                   {get; set;}
        public IDisponibilidadeAlteracaoOmnibeesResponse disponibilidadeResponse    {get; set;}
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

        public void definirIsModify(Boolean isModify) {
            this.isModify = isModify;
        }

        public void definirHospedesNomeadosDosQuartos(List<HospedesNomeadosOmnibees> hospedesNomeadosOmnibees) {
            this.hospedesNomeadosOmnibees = hospedesNomeadosOmnibees;
        }

        public void definirNumeroDaReserva(String numeroDaReserva) {
            this.numeroDaReserva = numeroDaReserva;
        }

        public void definirNumeroDoQuarto(String numeroDoQuarto) {
            this.numeroDoQuarto = numeroDoQuarto;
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

        // Informações irrelevantes para o processo de alteração de reservas, 
        // apenas estão aqui pois devem respeitar o contrato (interface)
        public Integer getNumeroDaPagina() {return null;}
        public String getIdentificadorDaResposta() {return null;}
        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoHotel> getAmenidadesDoHotel() {return null;}
        public List<ObterDisponiblidadeHoteisOmnibeesUseCase.IAmenidadeDoQuarto> getAmenidadesDosQuartos() {return null;}
        public List<Integer> getRegimesDeAlimentacao() {return null;}
    }

    public class AlterarReservaOmnibeesUseCaseException extends Exception {}
}