public without sharing class AtualizarHospedesUseCase {

    public static final string MSG_SUCESSO = 'Hóspede(s) atualizado(s) com Sucesso';
    public static final string MSG_FALHA = 'Erro ao atualizar Hóspede(s)';
<<<<<<< HEAD
    public static final string MSG_ALTERACAO_TARDIA = Label.labelModalAlterarHospedesModalMontrealConteudo;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

    private ResgateRepository resgateRepo;
    private HospedeRepository hospedeRepository;
    private AdministracaodeAssuntosRepository administracaodeAssuntosRepository;
    private UserRepository userRepository;
    private ContactRepository contactRepository;
    private CaseRepository caseRepository;
    private ProtocoloRepository protocoloRepository;
    private CaseFactory caseFactory;
    private AlterarReservaOmnibeesUseCase alterarReservaOmnibeesUseCase;
    private Log logIntegracoes;
    Entrada entrada;

    public AtualizarHospedesUseCase(Entrada entrada) {
        this.entrada = entrada;
        this.resgateRepo = new ResgateRepository();
        this.hospedeRepository = new HospedeRepository();
        this.administracaodeAssuntosRepository = new AdministracaodeAssuntosRepository();
        this.userRepository = new UserRepository();
        this.protocoloRepository = new ProtocoloRepository();
        this.caseRepository = new CaseRepository();
        this.contactRepository = new ContactRepository();
        this.caseFactory = new CaseFactory();
        this.logIntegracoes = new Log();
        this.alterarReservaOmnibeesUseCase = new AlterarReservaOmnibeesUseCase (
            new DisponibilidadeHoteisOmnibeesCallout(logIntegracoes), 
            new ObterReservaOmnibeesCallout(logIntegracoes), 
            new AlterarReservaOmnibeesCallout(logIntegracoes),
            new PesquisarHoteisCalloutOmnibees(logIntegracoes)
        );
    }

    public String atualizar() {
<<<<<<< HEAD
        try{           
            AlterarReservaOmnibeesUseCase.Entrada entradaDaUseCase = obterEntradaParaAlteracao();

            Boolean dataCancelamentoGratisMaiorIgualQueHoje = this.entrada.dataCancelamentoGratis >= Date.today();

            if(dataCancelamentoGratisMaiorIgualQueHoje){

=======
        try{
            AlterarReservaOmnibeesUseCase.Entrada entradaDaUseCase = obterEntradaParaAlteracao();

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse = this.alterarReservaOmnibeesUseCase.obterReserva(entradaDaUseCase);

            AlterarReservaOmnibeesUseCase.IDisponibilidadeAlteracaoOmnibeesResponse disponibilidadeResponse = alterarReservaOmnibeesUseCase.obterDisponibilidade(entradaDaUseCase);

            if(tarifasForamAlteradas(obterReservaResponse, disponibilidadeResponse)) {
                throw new AlterarReservaOmnibeesUseCase.AlterarReservaOmnibeesUseCaseException (
                    'Não foi possível prosseguir com a alteração pois as tarifas foram alteradas'
                );
            }

            AlterarReservaOmnibeesCallout.Entrada entradaParaEfetivacaoDaAlteracao = alterarReservaOmnibeesUseCase.iniciarAlteracao (
                entradaDaUseCase,
                obterReservaResponse,
                null //não é necessário montar novos RoomRates em alteração de hóspedes
            );

            Boolean confirmarAlteracao = true;
            alterarReservaOmnibeesUseCase.confirmarOuCancelarAlteracao(entradaParaEfetivacaoDaAlteracao, confirmarAlteracao);

<<<<<<< HEAD
        }

        List<Hospede__c> hospedesParaAtualizar = hospedeRepository.obterPor(this.entrada.idResgate, entrada.nomesAlterados.keyset());

=======
            List<Hospede__c> hospedesParaAtualizar = hospedeRepository.obterPor(this.entrada.idResgate, entrada.nomesAlterados.keyset());
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

            Id contaId;
            if(this.entrada.isCommunity) {
                contaId = this.userRepository.obterUsuarioLogado().AccountId;
            }
            else {
                contaId = this.resgateRepo.obterPorId(this.entrada.idResgate).Conta__c;
            }
            Contact contato = contactRepository.obterContatoPrincipalDa(contaId);
            Protocolo__c protocolo = geraProtocolo(contaId, contato);
            this.protocoloRepository.cadastrar(protocolo);
            Administracao_de_Assuntos__c assunto = administracaodeAssuntosRepository.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.ADICIONAR_OU_ALTERAR_HOSPEDES);

            Case casoCriado = caseFactory.criarCasoDeAlteracaoHospede (
                contaId, 
                protocolo.Id, 
                assunto.Id, 
                CasoTipoDeRegistro.GERAL, 
                contato.Id,
                this.entrada.idResgate
            );
            this.caseRepository.cadastrar(casoCriado);

            List<Hospede__c> hospedesAtualizados = new List<Hospede__c>();
            for(Hospede__c hospede : hospedesParaAtualizar){
                hospede.Name = entrada.nomesAlterados.get(hospede.Name);
                hospedesAtualizados.add(hospede);
            }

            if(!hospedesAtualizados.isEmpty()){
                this.hospedeRepository.atualizar(hospedesAtualizados);
            }

            this.logIntegracoes.salvar();

            enviarVoucher(this.entrada.idResgate);

<<<<<<< HEAD
            return dataCancelamentoGratisMaiorIgualQueHoje ? MSG_SUCESSO : MSG_ALTERACAO_TARDIA;            
            
=======
            return MSG_SUCESSO;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        }
        catch(Exception ex) {
            this.logIntegracoes.salvar();
            new Log().excecao(ex);
            return MSG_FALHA;
        }
    }

    private Boolean tarifasForamAlteradas (
        AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse,
        AlterarReservaOmnibeesUseCase.IDisponibilidadeAlteracaoOmnibeesResponse disponibilidadeResponse 
    ) {
        Map<String, OmnibeesData.RoomRate> roomRatesGetBookingsMap = mapearRoomRates(obterReservaResponse.obterRoomStays());
        Map<String, OmnibeesData.RoomRate> roomRatesHotelAvailMap = mapearRoomRates(disponibilidadeResponse.obterEstadiaEmQuartos());

        System.debug('roomRatesGetBookingsMap: ' + roomRatesGetBookingsMap);
        System.debug('roomRatesHotelAvailMap: ' + roomRatesHotelAvailMap);

        List<OmnibeesData.RoomRate> tarifasCorrespondentes = new List<OmnibeesData.RoomRate>();
        for(OmnibeesData.RoomRate tarifa: roomRatesHotelAvailMap.values()) {
            if(roomRatesGetBookingsMap.containsKey(montarChaveDoMapaDeRoomRates(tarifa))) {
                tarifasCorrespondentes.add(tarifa);
            }
        }

        return tarifasCorrespondentes.size() != roomRatesGetBookingsMap.values().size();
    }

    private Map<String, OmnibeesData.RoomRate> mapearRoomRates(List<OmnibeesData.RoomStay> roomStays) {
        Map<String, OmnibeesData.RoomRate> mapRoomRate = new Map<String, OmnibeesData.RoomRate>();

        for(OmnibeesData.RoomStay quarto : roomStays) {
            for(OmnibeesData.RoomRate tarifa : quarto.RoomRates) {
                mapRoomRate.put(montarChaveDoMapaDeRoomRates(tarifa), tarifa);
            }
        }

        return mapRoomRate;
    }

    private static String montarChaveDoMapaDeRoomRates(OmnibeesData.RoomRate tarifa) {
        return String.valueOf(tarifa.RoomID + '_' + tarifa.RatePlanID + '_' + tarifa.Total.AmountAfterTax.setScale(2));
    }

    @future(callout=true)
    public static void enviarVoucher(Id resgateId) {
        try {
            ResgateRepository resgateRepo = new ResgateRepository();
            Resgate__c resgate = resgateRepo.obterPorId(resgateId);
            Boolean enviadoComSucesso = new EmailDeVoucherDeReserva(new ResgateWrapper(resgate), true).enviar();
            System.debug('enviado com sucesso > '+ enviadoComSucesso);
            if(enviadoComSucesso) {
                resgate.Data_de_envio_do_voucher__c = Datetime.now();
                resgateRepo.atualizar(resgate);
            }
        }
        catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private AlterarReservaOmnibeesUseCase.Entrada obterEntradaParaAlteracao() {
        AlterarReservaOmnibeesUseCase.Entrada entrada = new AlterarReservaOmnibeesUseCase.Entrada();
        entrada.codigoDoHotel = this.entrada.codigoDoHotel;
        entrada.dataDeCheckIn = this.entrada.dataDeCheckIn;
        entrada.dataDeCheckOut = this.entrada.dataDeCheckOut;
        entrada.hospedesDosQuartos = this.entrada.hospedesDosQuartos;
        entrada.hospedesNomeados = this.entrada.hospedesNomeados;
        entrada.numeroDaReserva = this.entrada.numeroDaReserva;
        entrada.numeroDoQuarto = this.entrada.numeroDoQuarto;
        entrada.nomesAlterados = this.entrada.nomesAlterados;
        return entrada;
    }

    private static Protocolo__c geraProtocolo(Id contaId, Contact contato) {
        Protocolo__c prot = new Protocolo__c();
        prot.Conta__c = contaId;
        prot.Contato__c = contato.Id;
        prot.Origem__c = ProtocoloPicklistsValues.PORTAL_DO_CLIENTE;
        return prot;
    }

    public class Entrada {
        public Id idResgate                                     {get; set;}
        public Boolean isCommunity                              {get; set;}
        public Boolean alterarDatas                             {get; set;}
        public Integer codigoDoHotel                            {get; set;}
        public Date dataDeCheckIn                               {get; set;}
        public Date dataDeCheckOut                              {get; set;}
        public String numeroDaReserva                           {get; set;}
        public String numeroDoQuarto                            {get; set;}
        public List<HospedesNomeadosOmnibees> hospedesNomeados  {get; set;}
        public List<HospedesOmnibees> hospedesDosQuartos        {get; set;}
        public Map<String,String> nomesAlterados                {get; set;}
<<<<<<< HEAD
        public Date dataCancelamentoGratis                      {get; set;}

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }
}