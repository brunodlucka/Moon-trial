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
    private Map<Id, Integer> mapPontuacaoProduto;
    private Integer fixDiferencaPontuacao;
    private ItemdeResgateRepository itemResgateRepo;
    Output output;

    public AlterarDataReservaUseCase(Resgate__c resgate) {
        this.log = new Log();
        this.resgate = resgate;
        this.mapPontuacaoProduto = new Map<Id, Integer>();
        this.resgateRepo = new ResgateRepository();
        this.caseRepo = new CaseRepository();
        this.assetRepo = new AssetRepository();
        this.protoRepo = new ProtocoloRepository();
        this.assuntoRepo = new AdministracaodeAssuntosRepository();
        this.accountRepo = new AccountRepository();
        this.contactRepo = new ContactRepository();
        this.fixDiferencaPontuacao = 0;
        this.itemResgateRepo = new ItemdeResgateRepository();
        this.output = new Output();
    }

    private Boolean isCommunity(){return Site.getSiteId() != null;}

    public Output executarAlteracao(Entrada entrada)
    {
        AlterarReservaOmnibeesUseCase alterarReserva = new AlterarReservaOmnibeesUseCase (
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
        if(entrada.diferencaPontuacao != 0)
        {
            atualizarAtivos(entrada.mapAssinaturasAtivas, entrada.ativosDevolvidos, this.resgate.Id);
        }

        this.resgate.Check_In__c = ResgateFactory.convertDatetime(entrada.entradaUseCase.dataDeCheckIn, horarios.obterHoraDeCheckIn());
        this.resgate.Check_Out__c = ResgateFactory.convertDatetime(entrada.entradaUseCase.dataDeCheckOut, horarios.obterHoraDeCheckOut());

        this.resgate.Pontuacao_da_reserva__c = this.resgate.Pontuacao_da_reserva__c + entrada.diferencaPontuacao;
        this.resgate.Data_Cancelamento_Gratis__c = entradaNova.dataCancelamentoGratis;
        this.resgate.Valor__c = entradaNova.valorTotalReservaAposTaxas;
        this.resgateRepo.atualizar(this.resgate);
        this.itemResgateRepo.atualizar(atualizarItensDeResgate(this.resgate));

        salvarLogs();

        enviarVoucher(this.resgate.Id);

        return output;
    }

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
            Boolean enviadoComSucesso = new EmailDeVoucherDeReserva(new ResgateWrapper(resgate)).enviar();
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

    private void atualizarAtivos(Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas, List<Asset> ativosDevolvidos, Id idDoResgate) {
        List<Asset> lstAtivos = new List<Asset>();
        if(ativosDevolvidos == null || ativosDevolvidos.isEmpty()) {
            Map<SubscriptionOmnibees, List<Asset>> mapaDeListaDeAtivosPorAssinatura = montarMapaDeListaDeAtivosPorAssinatura(mapAssinaturasAtivas);

            for(SubscriptionOmnibees assinatura : mapaDeListaDeAtivosPorAssinatura.keySet()) {
                List<Asset> todosAtivosDeUmaAssinatura = mapaDeListaDeAtivosPorAssinatura.get(assinatura);
                Integer qtdDiariasUtilizadasDeUmaAssinatura = assinatura.diariasSelecionadas;
                Integer ativosAdicionados = 0;
                for(Asset ativo : todosAtivosDeUmaAssinatura) {
                    if(ativosAdicionados < qtdDiariasUtilizadasDeUmaAssinatura) {
                        ativo.Status = AssetPickListsValues.RESERVADO;
                        ativo.Resgate__c = idDoResgate;
                        ativo.Data_de_Utilizacao__c = Date.today();
                        lstAtivos.add(ativo);
                        ativosAdicionados++;
                    }
                }
            }
        } 
        else {
            for(Asset ativo: ativosDevolvidos) {
                ativo.Status = AssetPickListsValues.DISPONIVEL;
                ativo.Data_de_Utilizacao__c = null;
                ativo.Resgate__c = null;
                lstAtivos.add(ativo);
            }
        }

        this.assetRepo.atualizar(lstAtivos);
    }

    private Map<SubscriptionOmnibees, List<Asset>> montarMapaDeListaDeAtivosPorAssinatura(Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas) {
        List<Asset> ativosDisponiveisDasAssinaturas = this.assetRepo.obterDisponiveisPorAssinatura(mapAssinaturasAtivas.keySet());

        Map<SubscriptionOmnibees, List<Asset>> mapaDeListaDeAtivosPorAssinatura = new Map<SubscriptionOmnibees, List<Asset>>();

        for(Asset ativo : ativosDisponiveisDasAssinaturas) {
            SubscriptionOmnibees sub = obterAssinaturaDoAtivo(ativo, mapAssinaturasAtivas.values());
            if(mapaDeListaDeAtivosPorAssinatura.containsKey(sub)) {
                mapaDeListaDeAtivosPorAssinatura.get(sub).add(ativo);
            }
            else {
                mapaDeListaDeAtivosPorAssinatura.put(sub, new List<Asset>{ativo});
            }
        }

        return mapaDeListaDeAtivosPorAssinatura;
    }
    
    private SubscriptionOmnibees obterAssinaturaDoAtivo(Asset asset, List<SubscriptionOmnibees> assinaturas) {
        SubscriptionOmnibees assinaturaReturn;
        for(SubscriptionOmnibees assinatura : assinaturas) {
            if(assinatura.idDaAssinatura == asset.SBQQ__CurrentSubscription__c) {
                assinaturaReturn = assinatura;
                break;
            }
        }
        return assinaturaReturn;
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

    private void criarCaso(Account conta, Contact contato, Protocolo__c protocolo) 
    {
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

        if(String.isBlank(output.msgErro)) {
            if(this.output.quartosDisponiveis.size() != output.roomRatesGetBooking.size()) {
                this.output.msgErro = Label.msgAlterarReservaQuartoIndisponivel;
            }
            else {
                Integer qtdDias = obterQuantidadeDeDias(entrada.entradaUseCase.dataDeCheckIn, entrada.entradaUseCase.dataDeCheckOut);
                System.debug('qtdDias >>>> ' + qtdDias);
                Map<String, List<Product2>> mapProdutos = mapearProdutos();
                String tipoProduto = this.assetRepo.obterTipoDeProdutoPorAssinatura(resgate.Id);
                System.debug('tipoProduto >>>> ' + JSON.serialize(tipoProduto));
                preencherMapaPontuacaoPorProduto(output.quartosDisponiveis, mapProdutos.get(tipoProduto));
                output.pontuacao = calcularPontuacao(output.quartosDisponiveis, qtdDias, mapProdutos.get(tipoProduto));

                Decimal diferencaPontuacao = (output.pontuacao - resgate.Pontuacao_da_reserva__c);
                Boolean isGreaterThanOrEqualZero = (diferencaPontuacao >= 0);
                this.output.diferencaPontuacao = Integer.valueOf(diferencaPontuacao.setScale(1).setScale(0));
                this.output.ativosDevolvidos = diariasASeremDevolvidas(output.diferencaPontuacao, isGreaterThanOrEqualZero);
                this.output.diferencaPontuacao += this.fixDiferencaPontuacao;
                System.debug('diferencaPontuacao >>>> ' + diferencaPontuacao);
                this.output.msgAlteracao = validarPontuacao(output.diferencaPontuacao, isGreaterThanOrEqualZero, output.ativosDevolvidos.size());
            }
        }

        salvarLogs();

        return this.output;
    }

    private static Integer obterQuantidadeDeDias(DateTime dataHoraEntrada, DateTime dataHoraSaida) {
        Date dataEntrada = dateTimeForDate(datahoraEntrada);
        Date dataSaida = dateTimeForDate(datahoraSaida);
        return dataEntrada.daysBetween(dataSaida);
    }

    private static Date dateTimeForDate(Datetime datahora) {
        return Date.newInstance(datahora.year(), datahora.month(), datahora.day());
    }

    private List<Asset> diariasASeremDevolvidas(Integer diferencaPontuacao, Boolean isNOKToRun) {
        List<Asset> ativos = new List<Asset>();
        if(isNOKToRun) {
            return ativos;
        }

        Set<String> setIds = new Set<String>{this.resgate.Id};
        Set<String> setAtivos = new Set<String>{AssetPickListsValues.RESERVADO};

        Integer pontuacaoAtivos = 0;
        for(Asset ativo : this.assetRepo.obterPorResgatesProdutoValorMinino(setIds, setAtivos)) {
            if(Math.abs(diferencaPontuacao) > pontuacaoAtivos) {
                pontuacaoAtivos += this.mapPontuacaoProduto.get(ativo.Product2Id);
                ativos.add(ativo);
                continue;
            }
            break;
        }
        this.fixDiferencaPontuacao = Math.abs(diferencaPontuacao) - pontuacaoAtivos;

        return ativos;
    }

    private static String validarPontuacao(Integer diferencaPontuacao, Boolean isGreaterThanOrEqualZero, Integer qtdDiariasDevolvidas) {
        String msgRetorno;
        if(!isGreaterThanOrEqualZero && diferencaPontuacao != 0) {
            msgRetorno = String.format(Label.msgAlterarReservaPontuacaoMenor, 
                        new List<String>{String.valueOf(Math.abs(diferencaPontuacao)), String.valueOf(qtdDiariasDevolvidas)});
        }
        else if(diferencaPontuacao == 0) {
            msgRetorno = Label.msgAlterarReservaPontuacaoIgual;
        }

        return msgRetorno;
    }

    private void preencherMapaPontuacaoPorProduto(List<OmnibeesData.RoomRate> roomRates, List<Product2> lstProduto) {
        for(OmnibeesData.RoomRate tarifa: roomRates) {
            Decimal fatorCambio = 1;
            if(tarifa.Total.CurrencyCode != null) {
                fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(tarifa.Total.CurrencyCode)).Cambio__c;
            }
            Decimal fatorTotal = fatorCambio * ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal();
            for(Product2 produto : lstProduto) {
                this.mapPontuacaoProduto.put(produto.Id, Integer.valueOf((produto.Valor_Maximo__c*fatorTotal).setScale(0)));
            }
        }
        System.debug('mapPontuacaoProduto >>>> ' + JSON.serialize(this.mapPontuacaoProduto));
    }

    private Decimal calcularPontuacao(List<OmnibeesData.RoomRate> roomRates, Integer qtdDias, List<Product2> lstProduto) {
        Decimal valorPontuacao = 0;
        Decimal amountAfterTaxTotalDaReserva = calcularAmountAfterTaxTotalDaReserva(roomRates);

        Decimal valorDaReservaPorDiaria = (amountAfterTaxTotalDaReserva / qtdDias).setScale(2); 

        Decimal valorTotalDaReservaAjustado = 0;

        for(Product2 produto : lstProduto) {
            Decimal valorMaximoProduto = produto.Valor_Maximo__c;
            if((valorDaReservaPorDiaria >= produto.Valor_Minimo__c && valorDaReservaPorDiaria <= valorMaximoProduto) 
            || 
            (produto.productCode.equalsIgnoreCase('BLACKTRIPLO') && valorDaReservaPorDiaria > valorMaximoProduto)) { //verificar
                valorTotalDaReservaAjustado = valorMaximoProduto * qtdDias;
                break;
            }
        }

        valorPontuacao = valorTotalDaReservaAjustado * ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal();
        System.debug('valorPontuacao >>> ' + valorPontuacao);

        return valorPontuacao;
    }

    private Decimal calcularAmountAfterTaxTotalDaReserva(List<OmnibeesData.RoomRate> roomRates) {
        Decimal amountAfterTaxTotalDaReserva = 0;
        for(OmnibeesData.RoomRate tarifa: roomRates) {
            Decimal fatorCambio = 1;
            if(tarifa.Total.CurrencyCode != null) {
                fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(tarifa.Total.CurrencyCode)).Cambio__c;
            }
            amountAfterTaxTotalDaReserva += (tarifa.Total.AmountAfterTax * fatorCambio);
        }
        System.debug('amountAfterTaxTotalDaReserva >>>> ' + amountAfterTaxTotalDaReserva);

        return amountAfterTaxTotalDaReserva;
    }

    private static Map<String,List<Product2>> mapearProdutos() {
        List<Product2> listaProdutos = new ProductRepository().obterTodosProdutosValidos();

        Map<String, List<Product2>> mapProdutos = new Map<String, List<Product2>>();
        for(Product2 produto: listaProdutos) {
            String productCode = 'TRIPLO';
            if(produto.ProductCode.contains('DUPLO')) {
                productCode = 'DUPLO';
            }
            if(mapProdutos.containsKey(productCode)) {
                mapProdutos.get(productCode).add(produto);
            }
            else {
                mapProdutos.put(productCode,new List<Product2>{produto});
            }
        } 
        return mapProdutos;
    }

    public class Entrada {
        public AlterarReservaOmnibeesUseCase.Entrada entradaUseCase {get; set;}
        public Integer diferencaPontuacao                           {get; set;}
        public List<Asset> ativosDevolvidos                         {get; set;}
        public Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas    {get; set;}
    }

    public class Output {
        public String msgAlteracao                                    {get; set;}
        public String msgErro                                         {get; set;}
        public Decimal pontuacao                                      {get; set;}
        public Integer diferencaPontuacao                             {get; set;}
        public List<Asset> ativosDevolvidos                           {get; set;}
        public Map<String, OmnibeesData.RoomRate> roomRatesGetBooking {get; set;}
        public Map<String, OmnibeesData.RoomRate> roomRatesGetAvail   {get; set;}
        public List<OmnibeesData.RoomRate> quartosDisponiveis         {get; set;}

        public Output() {
            this.quartosDisponiveis = new List<OmnibeesData.RoomRate>();
        }

        public void converterDa(AlterarReservaOmnibeesUseCase.Output resposta) {
            this.msgErro = resposta.msgErro;
            if(String.isBlank(msgErro)) {
                this.roomRatesGetBooking = mapearRoomRates(resposta.obterReservaResponse.obterRoomStays());
                this.roomRatesGetAvail = mapearRoomRates(resposta.disponibilidadeResponse.obterEstadiaEmQuartos());
                this.quartosDisponiveis = verificarQuartosDisponiveis(roomRatesGetBooking, roomRatesGetAvail);
                System.debug('novos RoomRates >>>> ' + JSON.serialize(this.quartosDisponiveis));
            }
        }
        
        public void mapearNovosRoomRates (
            AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse,
            AlterarReservaOmnibeesUseCase.IDisponibilidadeAlteracaoOmnibeesResponse disponibilidadeResponse
        ) {
            this.roomRatesGetBooking = mapearRoomRates(obterReservaResponse.obterRoomStays());
            this.roomRatesGetAvail = mapearRoomRates(disponibilidadeResponse.obterEstadiaEmQuartos());
            this.quartosDisponiveis = verificarQuartosDisponiveis(roomRatesGetBooking, roomRatesGetAvail);
            System.debug('novos RoomRates >>>> ' + JSON.serialize(this.quartosDisponiveis));
        }

        private Map<String, OmnibeesData.RoomRate> mapearRoomRates(List<OmnibeesData.RoomStay> roomStays) {
            Map<String, OmnibeesData.RoomRate> mapRoomRate = new Map<String, OmnibeesData.RoomRate>();

            for(OmnibeesData.RoomStay quarto : roomStays) {
                for(OmnibeesData.RoomRate tarifa : quarto.RoomRates) {
                    mapRoomRate.put(getKeyMap(tarifa, quarto.GuestCountsType), tarifa);
                }
            }

            return mapRoomRate;
        }

        // private Map<String, OmnibeesData.RoomRate> mapearRoomRates(List<OmnibeesData.RoomRate> roomRates, OmnibeesData.GuestCountsType guestCountsType)
        // {
        //     Map<String, OmnibeesData.RoomRate> mapRoomRate = new Map<String, OmnibeesData.RoomRate>();
        //     for(OmnibeesData.RoomRate tarifa: roomRates)
        //     {
        //         mapRoomRate.put(getKeyMap(tarifa, guestCountsType), tarifa);
        //     }
        //     return mapRoomRate;
        // }

        private List<OmnibeesData.RoomRate> verificarQuartosDisponiveis (
            Map<String, OmnibeesData.RoomRate> roomRatesGetBooking, 
            Map<String, OmnibeesData.RoomRate> roomRatesGetAvail
        ) {
            List<OmnibeesData.RoomRate> quartosDisponiveis = new List<OmnibeesData.RoomRate>();
            for(OmnibeesData.RoomRate tarifa: roomRatesGetAvail.values())
            {
                if(roomRatesGetBooking.containsKey(getKeyMap(tarifa, null)))
                {
                    quartosDisponiveis.add(tarifa);
                }
            }

            return quartosDisponiveis;
        }
    }

    private static String getKeyMap(OmnibeesData.RoomRate tarifa, OmnibeesData.GuestCountsType guestCountsType) {
        Integer adulto = 0;
        Integer crianca = 0;
        if(tarifa.TPA_Extensions != null){
            OmnibeesData.OccupationFor ocupacao = tarifa.TPA_Extensions.OccupationFor;
            adulto = ocupacao.Adults;
            crianca = ocupacao.Childs;
        }else if(guestCountsType != null) {
            for(OmnibeesData.GuestCount guest: guestCountsType.GuestCounts)
            {
                if(guest.AgeQualifyCode == OmnibeesData.AGE_QUALIFY_CODE_CHILD)
                {
                    crianca += guest.Count;
                }else if(guest.AgeQualifyCode == OmnibeesData.AGE_QUALIFY_CODE_ADULT)
                {
                    adulto += guest.Count;
                }
            }
        }

        return String.valueOf(tarifa.RoomID + '_' + tarifa.RatePlanID + '_' + adulto + '_' + crianca);
    }
}