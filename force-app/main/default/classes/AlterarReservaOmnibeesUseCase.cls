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

    public AlterarReservaOmnibeesUseCase (IDisponibilidadeAlteracaoOmnibeesCallOut disponibilidadeCallOut, 
                                          IObterReservaOmnibeesCallout obterReservaCallOut,
                                          IAlterarReservaOmnibeesCallout alterarReservaCallOut) 
    {
        this.disponibilidadeCallOut = disponibilidadeCallOut;
        this.obterReservaCallOut = obterReservaCallOut;
        this.alterarReservaCallOut = alterarReservaCallOut;
    }

    public AlterarReservaOmnibeesCallout.Entrada iniciarAlteracao(Entrada entrada) {
        AlterarReservaOmnibeesCallout.Entrada entradaAlterarReserva = new AlterarReservaOmnibeesCallout.Entrada();
        try{
            //1. Consultar GetBookings para recuperar o valor do elemento TransactionIdentifier
            IObterReservaOmnibeesResponse obterReservaResponse = this.obterReservaCallOut.obter(entrada.numeroDaReserva);

            //2. Consultar GetHotelAvail. Caso sejam retornados elementos de RoomRate, a alteração é válida. Caso contrário, a alteração é inválida. 
            ObterDisponibilidadeHoteisEntrada dispEntrada = new ObterDisponibilidadeHoteisEntrada();
            dispEntrada.definirCodigoDoHotel(entrada.codigoDoHotel);
            dispEntrada.definirDataDeCheckIn(entrada.dataDeCheckIn);
            dispEntrada.definirDataDeCheckOut(entrada.dataDeCheckOut);
            dispEntrada.definirHospedesDosQuartos(entrada.hospedesDosQuartos);
            
            IDisponibilidadeAlteracaoOmnibeesResponse disponibilidadeResponse = this.disponibilidadeCallOut.obter(dispEntrada);

            if(!disponibilidadeResponse.podeAlterarReserva()) {
                throw new AlterarReservaOmnibeesUseCaseException(Label.msgSemDispDeAlterarReserva);
            }

            //3. SendHotelResModify para iniciar o processo de alteração de reserva
            entradaAlterarReserva = requestToInitiate(entrada, obterReservaResponse);
            IAlterarReservaOmnibeesResponse iniciarAlteracao = this.alterarReservaCallOut.executar(entradaAlterarReserva, 'Initiate');

            //Se “Success”: {}, “WarningsType”: null, “ErrorsType”: null e “ResResponseType”: “Pending”, a chamada foi bem sucedida.
            //Se “Success”: null, “WarningsType” e “ErrorsType” diferentes de null e “ResResponseType” diferente de “Pending”, a chamada foi malsucedida.
            if(!iniciarAlteracao.alteracaoConcluidaComSucesso(false)) {
                throw new AlterarReservaOmnibeesUseCaseException(Label.msgFalhaInicioAlteracaoDeReserva);
            }

            if(obterReservaResponse.obterValorAposTaxas() != iniciarAlteracao.obterValorAposTaxas() && !entrada.alterarDatas) {
                throw new AlterarReservaOmnibeesUseCaseException(Label.msgValoresAposTaxasDiferentes);
            }
        }catch(Exception ex){
            throw new AlterarReservaOmnibeesUseCaseException(ex.getMessage());
        }

        return entradaAlterarReserva;
    }

    public void confirmarOuCancelarAlteracao(AlterarReservaOmnibeesCallout.Entrada entradaAlterarReserva, Boolean confirmar){
        String resStatus = 'Commit';
        if(!confirmar) {
            resStatus = 'Ignore';
        }

        //4. SendHotelResModify para finalizar ou cancelar o processo de alteração de reserva.
        IAlterarReservaOmnibeesResponse confirmarAlteracao = this.alterarReservaCallOut.executar(entradaAlterarReserva, resStatus);

        //Se “Success”: {}, “WarningsType”: null, “ErrorsType”: null e “ResResponseType”: “Committed” ou "Ignore", a chamada foi bem sucedida.
        //Se “Success”: null, “WarningsType” e “ErrorsType” diferentes de null e “ResResponseType” diferente de “Committed” ou "Ignore", a chamada foi malsucedida.
        if(!confirmarAlteracao.alteracaoConcluidaComSucesso(true)) {
            throw new AlterarReservaOmnibeesUseCaseException(Label.msgFalhaFimAlteracaoDeReserva);
        }
    }

    private AlterarReservaOmnibeesCallout.Entrada requestToInitiate(Entrada entrada, IObterReservaOmnibeesResponse obterReservaResponse) {
        AlterarReservaOmnibeesCallout.Entrada entradaCallout = new AlterarReservaOmnibeesCallout.Entrada();
        entradaCallout.numeroDaReserva = entrada.numeroDaReserva;
        entradaCallout.transactionIdentifier = obterReservaResponse.obterTransactionIdentifier();
        entradaCallout.numeroDoQuarto = entrada.numeroDoQuarto;
        entradaCallout.hospedesNomeados = entrada.hospedesNomeados;
        entradaCallout.guestCountsType = obterReservaResponse.obterGuestCountsType();
        entradaCallout.quartosTarifados = alterarDataCheckInCheckOut(entrada, obterReservaResponse.obterRoomRates(), entrada.alterarDatas);
        return entradaCallout;
    }

    private List<OmnibeesData.RoomRate> alterarDataCheckInCheckOut(Entrada entrada, List<OmnibeesData.RoomRate> roomRates, Boolean alterarDatas) {
        if(!alterarDatas){
            return roomRates;
        }
        List<OmnibeesData.RoomRate> roomRatesToReturn = new List<OmnibeesData.RoomRate>();

        if(entrada.dataDeCheckIn != null && entrada.dataDeCheckIn != roomRates[0].EffectiveDate){
            roomRates[0].EffectiveDate = entrada.dataDeCheckIn;
        }

        if(entrada.dataDeCheckOut != null && entrada.dataDeCheckIn != roomRates[0].ExpireDate){
            roomRates[0].ExpireDate = entrada.dataDeCheckOut;
        }
        roomRatesToReturn.addAll(roomRates);
        return roomRatesToReturn;
    }

    public interface IDisponibilidadeAlteracaoOmnibeesCallOut {
        IDisponibilidadeAlteracaoOmnibeesResponse obter(ObterDisponibilidadeHoteisEntrada requisicao);
    }

    public interface IDisponibilidadeAlteracaoOmnibeesResponse {
        Boolean podeAlterarReserva();
    }

    public interface IObterReservaOmnibeesCallout {
        IObterReservaOmnibeesResponse obter(String numeroDaReserva);   
    }

    public interface IObterReservaOmnibeesResponse {
        List<OmnibeesData.ResGuest> obterHospedesNomeados();
        List<OmnibeesData.RoomRate> obterRoomRates();
        OmnibeesData.GuestCountsType obterGuestCountsType();
        String obterTransactionIdentifier();
        Decimal obterValorAposTaxas();
    }

    public interface IAlterarReservaOmnibeesCallout {
        IAlterarReservaOmnibeesResponse executar(AlterarReservaOmnibeesCallout.Entrada entrada, String resStatus);
    }

    public interface IAlterarReservaOmnibeesResponse {
        Decimal obterValorAposTaxas();
        Boolean alteracaoConcluidaComSucesso(Boolean finalStep);
    }
    
    public class Entrada {
        public Boolean alterarDatas                             {get; set;}
        public Integer codigoDoHotel                            {get; set;}
        public Date dataDeCheckIn                               {get; set;}
        public Date dataDeCheckOut                              {get; set;}
        public String numeroDaReserva                           {get; set;}
        public String numeroDoQuarto                            {get; set;}
        public List<HospedesNomeadosOmnibees> hospedesNomeados  {get; set;}
        public List<HospedesOmnibees> hospedesDosQuartos        {get; set;}
        public List<String> hospedeASairDaReserva               {get; set;}
        public Map<String,String> hospedeAEntrarDaReserva       {get; set;}

        public Entrada()  {
            this.alterarDatas = false;
        }
    }

    public class ObterDisponibilidadeHoteisEntrada implements ObterDisponiblidadeHoteisOmnibeesUseCase.IRequisicao {
        private Integer codigoDoHotel;
        private Boolean temPlanoDuplo;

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

        public Integer getNumeroDaPagina() {
            return null;
        }

        public String getIdentificadorDaResposta() {
            return null;
        }
    }    

    public class AlterarReservaOmnibeesUseCaseException extends Exception {}
}