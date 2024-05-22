public without sharing class AlterarDataReservaUseCase {
    private Log log;
    private AccountRepository accountRepo;
    private AssetRepository assetRepo;
    private AdministracaodeAssuntosRepository assuntoRepo;
    private CaseRepository caseRepo;
    private ContactRepository contactRepo;
    private ProtocoloRepository protoRepo;
    private ResgateRepository resgateRepo;
    private Resgate__c resgate;
    private ItemdeResgateRepository itemResgateRepo;
    private SubscriptionRepository subRepo;
    private ContratoPaiRepository contratoPaiRepo;
    Output output;

    public AlterarDataReservaUseCase(Resgate__c resgate) {
        this.log = new Log();
        this.resgate = resgate;
        this.resgateRepo = new ResgateRepository();
        this.caseRepo = new CaseRepository();
        this.assetRepo = new AssetRepository();
        this.protoRepo = new ProtocoloRepository();
        this.assuntoRepo = new AdministracaodeAssuntosRepository();
        this.accountRepo = new AccountRepository();
        this.contactRepo = new ContactRepository();
        this.itemResgateRepo = new ItemdeResgateRepository();
        this.subRepo = new SubscriptionRepository();
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.output = new Output();
    }

    private Boolean isCommunity() { return Site.getSiteId() != null; }

    public Output executarAlteracao(Entrada entrada) {
        AlterarReservaOmnibeesUseCase alterarReserva = new AlterarReservaOmnibeesUseCase(
            new DisponibilidadeHoteisOmnibeesCallout(log), 
            new ObterReservaOmnibeesCallout(log), 
            new AlterarReservaOmnibeesCallout(log),
            new PesquisarHoteisCalloutOmnibees(log)
        );

        AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse = alterarReserva.obterReserva(entrada.entradaUseCase);
        AlterarReservaOmnibeesUseCase.IDisponibilidadeAlteracaoOmnibeesResponse disponibilidadeResponse = alterarReserva.obterDisponibilidade(entrada.entradaUseCase);

        this.output.mapearNovosRoomRates(obterReservaResponse, disponibilidadeResponse);

        List<OmnibeesData.RoomRate> novosRoomRates = this.output.quartosDisponiveis;

        AlterarReservaOmnibeesCallout.Entrada entradaNova = alterarReserva.iniciarAlteracao(entrada.entradaUseCase, obterReservaResponse, novosRoomRates);
        entradaNova.isCommit = true;

        configurarCenarioDeTeste();

        alterarReserva.confirmarOuCancelarAlteracao(entradaNova, true);

        HorariosDeHoteisOmnibees.IHorariosDeHoteisOmnibeesResponse horariosDeHoteisResponse = alterarReserva.obterHorariosDeCheckInEChekout(entrada.entradaUseCase.codigoDoHotel);
        HorariosDeHoteisOmnibees.IHorariosOmnibees horarios = horariosDeHoteisResponse.obterHorariosOmnibees();

        criarRegistros();
        if (entrada.diferencaValorReserva != 0) {
            atualizarAtivos(entrada.mapAssinaturasAtivas, entrada.entradaUseCase.dataDeCheckIn);
        }

        this.resgate.Check_In__c = ResgateFactory.convertDatetime(entrada.entradaUseCase.dataDeCheckIn, horarios.obterHoraDeCheckIn());
        this.resgate.Check_Out__c = ResgateFactory.convertDatetime(entrada.entradaUseCase.dataDeCheckOut, horarios.obterHoraDeCheckOut());

        this.resgate.Data_Cancelamento_Gratis__c = entradaNova.dataCancelamentoGratis;
        this.resgate.Valor__c = entradaNova.valorTotalReservaAposTaxas;
        this.resgateRepo.atualizar(this.resgate);
        this.itemResgateRepo.atualizar(atualizarItensDeResgate(this.resgate));

        salvarLogs();

        enviarVoucher(this.resgate.Id);

        return output;
    }

    // TODO: mover isso pra classe de teste
    private void configurarCenarioDeTeste() {
        if(Test.isRunningTest()) {
            MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

            StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
            mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesCommit');
            multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);

            StaticResourceCalloutMock mockHorarios = new StaticResourceCalloutMock();
            mockHorarios.setStaticResource('PesquisarHoteisOmnibeesSucesso');
            multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', mockHorarios);

            Test.setMock(HttpCalloutMock.class, multiStaticMock);
        }
    }

    private List<Item_de_resgate__c> atualizarItensDeResgate(Resgate__c resgate) {
        List<Item_de_resgate__c> itens = itemResgateRepo.obterQuartosPor(resgate.Id);
        for(Item_de_resgate__c item : itens){
            item.Politica_de_cancelamento__c = obterMensagemDePoliticaDeCancelamentoGratis(resgate.Data_Cancelamento_Gratis__c);
        }

        return itens;
    }

    private String obterMensagemDePoliticaDeCancelamentoGratis(Date dataDeCancelamentoGratis) {
        String refundableDateFormated = dataDeCancelamentoGratis.format();
        List<Object> parameter = new List<Object>{refundableDateFormated};

        String refundableOffseUnitMultiplierLabel = System.Label.LABS_SF_Cancel_Penalties_Refundable_Offset_Unit_Multiplier;
        return String.format(refundableOffseUnitMultiplierLabel,parameter);

    }

    private void criarRegistros() {
        Account conta = this.accountRepo.obterPorId(this.resgate.Conta__c);
        Contact contato = this.contactRepo.obterContatoPrincipalDa(conta);

        Protocolo__c protocolo = criarProtocolo(conta, contato);
        criarCaso(conta, contato, protocolo);
    }

    @future(callout=true)
    public static void enviarVoucher(Id resgateId) {
        try {
            ResgateRepository resgateRepo = new ResgateRepository();
            Resgate__c resgate = resgateRepo.obterPorId(resgateId);
            Boolean enviadoComSucesso = new EmailDeVoucherDeReserva(new ResgateWrapper(resgate), true).enviar();
            System.debug('enviado com sucesso > ' + enviadoComSucesso);
            if(enviadoComSucesso) {
                resgate.Data_de_envio_do_voucher__c = Datetime.now();
                resgateRepo.atualizar(resgate);
            }
        }
        catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private void atualizarAtivos(Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas, Date dateCheckin) {
        Map<Id, List<Asset>> subAtivosMap = new Map<Id, List<Asset>>();
        Contrato_Pai__c contratoPai = this.contratoPaiRepo.obterPor(this.resgate.Conta__c);
        List<SBQQ__Subscription__c> lstAssinaturasAtivas = this.subRepo.obterPorAccountIdCheckinEAtivosReservadosDoResgate(this.resgate.Conta__c, dateCheckin, this.resgate.Id);

        // realiza rollback dos ativos reservados no resgate alterado
        for (SBQQ__Subscription__c subItem : lstAssinaturasAtivas) {
            for (Asset ativoSub : subItem.SBQQ__CoveredAssets__r) {
                if (ativoSub.Status == AssetPickListsValues.RESERVADO) {
                    ativoSub.Status = contratoPai?.Em_Carencia_Contratual__c ? AssetPickListsValues.INDISPONIVEL : AssetPickListsValues.DISPONIVEL;
                    ativoSub.Data_de_Utilizacao__c = null;
                    ativoSub.Resgate__c = null;
                }
            }

            subAtivosMap.put(subItem.Id, subItem.SBQQ__CoveredAssets__r);
        }

        // realiza o consumo dos ativos de assinaturas com diarias selecionadas
        for (SubscriptionOmnibees subSelecionadaFront : mapAssinaturasAtivas.values()) {
            Integer diariasConsumidas = 0;
            if (subSelecionadaFront.diariasSelecionadas > 0) {
                List<Asset> ativosRelacionados = subAtivosMap.get(subSelecionadaFront.idDaAssinatura);
                for (Asset ativoConsumido : ativosRelacionados) {
                    ativoConsumido.Status = AssetPickListsValues.RESERVADO;
                    ativoConsumido.Resgate__c = this.resgate.Id;
                    ativoConsumido.Data_de_Utilizacao__c = Date.today();

                    diariasConsumidas++;
                    if (subSelecionadaFront.diariasSelecionadas == diariasConsumidas) { break; }
                }

                subAtivosMap.put(subSelecionadaFront.idDaAssinatura, ativosRelacionados);
            }
        }

        // transforma o map de ativos por assinatura em uma lista de ativos para atualização DML
        List<Asset> ativosParaAtualizar = new List<Asset>();
        for (List<Asset> listAtivos : subAtivosMap.values()) {
            ativosParaAtualizar.addAll(listAtivos);
        }

        this.assetRepo.atualizar(ativosParaAtualizar);
    }

    private Protocolo__c criarProtocolo(Account conta, Contact contato) {
        if(isCommunity()) {
            Protocolo__c protocolo = new Protocolo__c();
            protocolo.Origem__c = 'Portal do Cliente';
            protocolo.Conta__c = conta.Id;
            protocolo.Contato__c = contato.Id;
            this.protoRepo.cadastrar(protocolo);
            return protocolo;
        }

        return this.protoRepo.obterUltimoProtocoloCriadoDa(conta);
    }

    private void criarCaso(Account conta, Contact contato, Protocolo__c protocolo) {
        Administracao_de_Assuntos__c assunto = this.assuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.ALTERAR_PERIODO_DA_RESERVA);

        Case casoAlteracaoData = new Case();
        casoAlteracaoData.Protocolo__c = protocolo.Id;
        casoAlteracaoData.Categoria__c = CasePickListsValues.AUTOMATICO;
        casoAlteracaoData.Status = CasePickListsValues.FINALIZADO;
        casoAlteracaoData.Assunto__c = assunto?.Id;
        casoAlteracaoData.AccountId = conta.Id;
        casoAlteracaoData.ContactId = contato.Id;
        casoAlteracaoData.Tipo_de_atendimento__c = CasePickListsValues.RECEPTIVO;
        casoAlteracaoData.Priority = CasePickListsValues.PRIORIDADE_MEDIA;
        casoAlteracaoData.Resgate__c = this.resgate.Id;
        this.caseRepo.cadastrar(casoAlteracaoData);
    }

    private void salvarLogs() {
        this.log.salvar();
    }

    public Output verificarDisponilidade(Entrada entrada) {
        AlterarReservaOmnibeesUseCase alterarReserva = new AlterarReservaOmnibeesUseCase (
            new DisponibilidadeHoteisOmnibeesCallout(log),
            new ObterReservaOmnibeesCallout(log), 
            new AlterarReservaOmnibeesCallout(log),
            new PesquisarHoteisCalloutOmnibees(log)
        );

        this.output.converterDa(alterarReserva.alteracaoDisponivel(entrada.entradaUseCase));

        if (String.isBlank(output.msgErro)) {
            if(this.output.quartosDisponiveis.size() != this.output.roomRatesGetBooking.size()) {
                this.output.msgErro = Label.msgAlterarReservaQuartoIndisponivel;
            }
            else {
                if (this.output?.valorTotalReserva == null || this.output.valorTotalReserva == 0 || this.resgate.Valor__c == null || this.resgate.Valor__c == 0) {
                    throw new GenericException('Não foi possível obter os valores da reserva');
                }

                this.output.diferencaValorReserva = this.output.valorTotalReserva - this.resgate.Valor__c;
            }
        }

        salvarLogs();

        return this.output;
    }

    public class Entrada {
        public AlterarReservaOmnibeesUseCase.Entrada entradaUseCase {get; set;}
        public Decimal diferencaValorReserva                        {get; set;}
        public Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas    {get; set;}
    }

    public class Output {
        public String msgErro                                         {get; set;}
        public Decimal valorTotalReserva                              {get; set;}
        public Decimal diferencaValorReserva                          {get; set;}
        public List<Asset> ativosDevolvidos                           {get; set;}
        public Map<String, OmnibeesData.RoomRate> roomRatesGetBooking {get; set;}
        public Map<String, OmnibeesData.RoomRate> roomRatesGetAvail   {get; set;}
        public List<OmnibeesData.RoomRate> quartosDisponiveis         {get; set;}

        public Output() {
            this.quartosDisponiveis = new List<OmnibeesData.RoomRate>();
        }

        public void converterDa(AlterarReservaOmnibeesUseCase.Output resposta) {
            this.msgErro = resposta.msgErro;
            if (String.isBlank(msgErro)) {
                this.roomRatesGetBooking = mapearRoomRatesGetBookings(resposta.obterReservaResponse.obterRoomStays());
                this.roomRatesGetAvail = mapearRoomRatesGetHotelAvailCustom(resposta.disponibilidadeResponse.obterEstadiaEmQuartos());
                this.quartosDisponiveis = verificarQuartosDisponiveis(roomRatesGetBooking, roomRatesGetAvail);

                System.debug('DEBUG MW GetBookings >>> ' + JSON.serializePretty(this.roomRatesGetBooking));
                System.debug('DEBUG MW GetAvailable >>> ' + JSON.serializePretty(this.roomRatesGetAvail));
                System.debug('DEBUG MW QuartosDisponiveis >>> ' + JSON.serializePretty(this.quartosDisponiveis));

                this.valorTotalReserva = 0;
                for (OmnibeesData.RoomRate rr : this.quartosDisponiveis) {
                    Decimal fatorCambio = 1;
            
                    if (rr.obterCurrencyCode() != null) {	
                        fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(rr.obterCurrencyCode())).Cambio__c;
                    }
    
                    if (rr.getTotalAfterTax() != null) {
                        this.valorTotalReserva += rr.getTotalAfterTax() * fatorCambio;
                    }
                }
            }
        }
        
        public void mapearNovosRoomRates(
            AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse,
            AlterarReservaOmnibeesUseCase.IDisponibilidadeAlteracaoOmnibeesResponse disponibilidadeResponse
        ) {
            this.roomRatesGetBooking = mapearRoomRatesGetBookings(obterReservaResponse.obterRoomStays());
            this.roomRatesGetAvail = mapearRoomRatesGetHotelAvailCustom(disponibilidadeResponse.obterEstadiaEmQuartos());
            this.quartosDisponiveis = verificarQuartosDisponiveis(roomRatesGetBooking, roomRatesGetAvail);
        }

        private Map<String, OmnibeesData.RoomRate> mapearRoomRatesGetBookings(List<OmnibeesData.RoomStay> roomStays) {
            Map<String, OmnibeesData.RoomRate> mapRoomRate = new Map<String, OmnibeesData.RoomRate>();

            for (OmnibeesData.RoomStay quarto : roomStays) {
                for (OmnibeesData.RoomRate tarifa : quarto.RoomRates) {
                    mapRoomRate.put(getKeyMap(tarifa, quarto.GuestCountsType, String.valueOf(quarto.RPH)), tarifa);
                }
            }

            return mapRoomRate;
        }

        private Map<String, OmnibeesData.RoomRate> mapearRoomRatesGetHotelAvailCustom(List<OmnibeesData.RoomStay> roomStays) {
            Map<String, OmnibeesData.RoomRate> mapRoomRate = new Map<String, OmnibeesData.RoomRate>();

            for (OmnibeesData.RoomStay quarto : roomStays) {
                for (OmnibeesData.RoomRate tarifa : quarto.RoomRates) {
                    mapRoomRate.put(getKeyMap(tarifa, quarto.GuestCountsType, String.valueOf(tarifa.RoomStayCandidateRPH)), tarifa);
                }
            }

            return mapRoomRate;
        }

        private List<OmnibeesData.RoomRate> verificarQuartosDisponiveis(
            Map<String, OmnibeesData.RoomRate> roomRatesGetBooking, 
            Map<String, OmnibeesData.RoomRate> roomRatesGetAvail
        ) {
            List<OmnibeesData.RoomRate> quartosDisponiveis = new List<OmnibeesData.RoomRate>();
            for (OmnibeesData.RoomRate tarifa : roomRatesGetAvail.values()) {
                if (roomRatesGetBooking.containsKey(getKeyMap(tarifa, null, String.valueOf(tarifa.RoomStayCandidateRPH)))) {
                    quartosDisponiveis.add(tarifa);
                }
            }

            return quartosDisponiveis;
        }
    }

    private static String getKeyMap(OmnibeesData.RoomRate tarifa, OmnibeesData.GuestCountsType guestCountsType, String rph) {
        Integer adulto = 0;
        Integer crianca = 0;

        if (guestCountsType != null) {
            for (OmnibeesData.GuestCount guest : guestCountsType.GuestCounts) {
                if (guest.AgeQualifyCode == OmnibeesData.AGE_QUALIFY_CODE_CHILD) { crianca += guest.Count; }
                else if (guest.AgeQualifyCode == OmnibeesData.AGE_QUALIFY_CODE_ADULT) { adulto += guest.Count; }
            }
        } else if (tarifa.TPA_Extensions?.OccupationFor != null) {
            OmnibeesData.OccupationFor ocupacao = tarifa.TPA_Extensions.OccupationFor;
            adulto = ocupacao.Adults;
            crianca = ocupacao.Childs;
        }

        return String.valueOf(tarifa.RoomID + '_' + tarifa.RatePlanID + '_' + adulto + '_' + crianca + '_' + rph);
    }
}