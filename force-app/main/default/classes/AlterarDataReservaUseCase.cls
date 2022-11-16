public without sharing class AlterarDataReservaUseCase 
{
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

    public AlterarDataReservaUseCase(Resgate__c resgate)
    {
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
    }

    private Boolean isCommunity(){return Site.getSiteId() != null;}

    public Output executarAlteracao(Entrada entrada)
    {      
        Output output = new Output(); 
        AlterarReservaOmnibeesUseCase alterarReserva = new AlterarReservaOmnibeesUseCase(new DisponibilidadeHoteisOmnibeesCallout(log), 
                                                                                            new ObterReservaOmnibeesCallout(log), 
                                                                                            new AlterarReservaOmnibeesCallout(log));

        AlterarReservaOmnibeesCallout.Entrada entradaNova = alterarReserva.iniciarAlteracao(entrada.entradaUseCase);
        entradaNova.isCommit = true;

        if(Test.isRunningTest())
        {
            MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

            StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
            mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesCommit');
            multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);
    
            Test.setMock(HttpCalloutMock.class, multiStaticMock);
        }

        alterarReserva.confirmarOuCancelarAlteracao(entradaNova, true);
        
        criarRegistros();
        if(entrada.diferencaPontuacao != 0)
        {
            atualizarAtivos(entrada.mapAssinaturasAtivas, entrada.ativosDevolvidos, this.resgate.Id);
        }

        this.resgate.Check_In__c = entrada.entradaUseCase.dataDeCheckIn;
        this.resgate.Check_Out__c = entrada.entradaUseCase.dataDeCheckOut;
        this.resgate.Pontuacao_da_reserva__c = this.resgate.Pontuacao_da_reserva__c + entrada.diferencaPontuacao;
        this.resgate.Data_Cancelamento_Gratis__c = entradaNova.dataCancelamentoGratis;
        this.resgate.Valor__c = entradaNova.valorTotalReservaAposTaxas;
        this.resgateRepo.atualizar(this.resgate);
                
        salvarLogs();
                
        return output;
    }
    
    private void criarRegistros() 
    {
        Account conta = this.accountRepo.obterPorId(this.resgate.Conta__c);
        Contact contato = this.contactRepo.obterContatoPrincipalDa(conta);

        Protocolo__c protocolo = criarProtocolo(conta, contato);
        criarCaso(conta, contato, protocolo);
    }

    private void atualizarAtivos(Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas, List<Asset> ativosDevolvidos, Id idDoResgate)
    {
        List<Asset> lstAtivos = new List<Asset>();
        system.debug('ativosDevolvidos: '+ativosDevolvidos);
        if(ativosDevolvidos == null || ativosDevolvidos.isEmpty())
        {
            Map<SubscriptionOmnibees, List<Asset>> mapaDeListaDeAtivosPorAssinatura = montarMapaDeListaDeAtivosPorAssinatura(mapAssinaturasAtivas);
            system.debug('>>>>>>>> mapaDeListaDeAtivosPorAssinatura: '+mapaDeListaDeAtivosPorAssinatura.keySet());

            for(SubscriptionOmnibees assinatura : mapaDeListaDeAtivosPorAssinatura.keySet()) {
                List<Asset> todosAtivosDeUmaAssinatura = mapaDeListaDeAtivosPorAssinatura.get(assinatura);
                Integer qtdDiariasUtilizadasDeUmaAssinatura = assinatura.diariasSelecionadas;
                system.debug('>>>>>>>> todosAtivosDeUmaAssinatura: '+todosAtivosDeUmaAssinatura);
                system.debug('>>>>>>>> qtdDiariasUtilizadasDeUmaAssinatura: '+qtdDiariasUtilizadasDeUmaAssinatura);

                Integer ativosAdicionados = 0;
                for(Asset ativo : todosAtivosDeUmaAssinatura) {
                    system.debug('>>>>>>>> ativosAdicionados: '+ativosAdicionados);

                    if(ativosAdicionados < qtdDiariasUtilizadasDeUmaAssinatura) {
                        ativo.Status = AssetPickListsValues.RESERVADO;
                        ativo.Resgate__c = idDoResgate;
                        ativo.Data_de_Utilizacao__c = Date.today();                        
                        lstAtivos.add(ativo);
                        ativosAdicionados++;
                    }
                }
            }
        } else {
            for(Asset ativo: ativosDevolvidos)
            {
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

    private Protocolo__c criarProtocolo(Account conta, Contact contato)
    {
        if(isCommunity()) 
        {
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


    public Output verificarDisponilidade(Entrada entrada)
    {
        Output output = new Output();
        
        AlterarReservaOmnibeesUseCase alterarReserva = new AlterarReservaOmnibeesUseCase(new DisponibilidadeHoteisOmnibeesCallout(log), 
                                                                                            new ObterReservaOmnibeesCallout(log), 
                                                                                            new AlterarReservaOmnibeesCallout(log));

        output.converterDa(alterarReserva.alteracaoDisponivel(entrada.entradaUseCase));

        if(String.isBlank(output.msgErro))
        {
            if(output.quartosDisponiveis.size() != output.roomRatesGetBooking.size())
            {
                output.msgErro = Label.msgAlterarReservaQuartoIndisponivel;
            }else
            {
                Integer qtdDias = obterQuantidadeDeDias(entrada.entradaUseCase.dataDeCheckIn, entrada.entradaUseCase.dataDeCheckOut);
                Map<String, List<Product2>> mapProdutos = mapearProdutos();
                String tipoProduto = this.assetRepo.obterTipoDeProdutoPorAssinatura(resgate.Id);
                output.pontuacao = calcularPontuacao(output.quartosDisponiveis, qtdDias, mapProdutos.get(tipoProduto));

                Decimal diferencaPontuacao = (output.pontuacao - resgate.Pontuacao_da_reserva__c);
                Boolean isGreaterThanOrEqualZero = (diferencaPontuacao >= 0);
                output.diferencaPontuacao = Integer.valueOf(diferencaPontuacao.setScale(1).setScale(0));

                output.ativosDevolvidos = diariasASeremDevolvidas(output.diferencaPontuacao, isGreaterThanOrEqualZero);
                system.debug('>>>>>>>>>> fixDiferencaPontuacao: '+this.fixDiferencaPontuacao);
                output.diferencaPontuacao += this.fixDiferencaPontuacao;
                system.debug('>>>>>>>>>> output.diferencaPontuacao: '+output.diferencaPontuacao);
                output.msgAlteracao = validarPontuacao(output.diferencaPontuacao, isGreaterThanOrEqualZero, output.ativosDevolvidos.size());
            }
        }    
        return output;
    }

    private static Integer obterQuantidadeDeDias(DateTime dataHoraEntrada, DateTime dataHoraSaida) 
    {
        Date dataEntrada = dateTimeForDate(datahoraEntrada);
        Date dataSaida = dateTimeForDate(datahoraSaida);
        return dataEntrada.daysBetween(dataSaida);
    }

    private static Date dateTimeForDate(Datetime datahora) 
    {
        return Date.newInstance(datahora.year(), datahora.month(), datahora.day());
    }

    private List<Asset> diariasASeremDevolvidas(Integer diferencaPontuacao, Boolean isNOKToRun)
    {
        List<Asset> ativos = new List<Asset>();
        if(isNOKToRun)
        {
            return ativos;
        }

        Set<String> setIds = new Set<String>{this.resgate.Id};
        Set<String> setAtivos = new Set<String>{AssetPickListsValues.RESERVADO};

        Integer pontuacaoAtivos = 0;

        for(Asset ativo : this.assetRepo.obterPorResgatesProdutoValorMinino(setIds, setAtivos)) 
        {
            system.debug('>>>>>>>>>> diferencaPontuacao: '+diferencaPontuacao);
            system.debug('>>>>>>>>>> pontuacaoAtivos: '+pontuacaoAtivos);
            if(Math.abs(diferencaPontuacao) > pontuacaoAtivos)
            {
                pontuacaoAtivos += this.mapPontuacaoProduto.get(ativo.Product2Id);
                ativos.add(ativo);
                continue;
            }
            break;
        }
        this.fixDiferencaPontuacao = Math.abs(diferencaPontuacao) - pontuacaoAtivos;

        return ativos;
    }

    private static String validarPontuacao(Integer diferencaPontuacao, Boolean isGreaterThanOrEqualZero, Integer qtdDiariasDevolvidas) 
    {
        String msgRetorno;
        if(!isGreaterThanOrEqualZero && diferencaPontuacao != 0)
        {
            msgRetorno = String.format(Label.msgAlterarReservaPontuacaoMenor, 
                        new List<String>{String.valueOf(Math.abs(diferencaPontuacao)), String.valueOf(qtdDiariasDevolvidas)});
        }else if(diferencaPontuacao == 0)
        {
            msgRetorno = Label.msgAlterarReservaPontuacaoIgual;
        }

        return msgRetorno;
    }

    private Decimal calcularPontuacao(List<OmnibeesData.RoomRate> roomRates, Integer qtdDias, List<Product2> lstProduto) 
    {
        Decimal valorPontuacao = 0;

        for(OmnibeesData.RoomRate tarifa: roomRates)
        {
            Decimal fatorCambio = 1;
            
            if(tarifa.Total.CurrencyCode != null)
            {	
                fatorCambio = Conversao_Moeda_Omnibees__mdt.getInstance('X'+String.valueOf(tarifa.Total.CurrencyCode)).Cambio__c;
            }            
            Decimal valorMinimoDiario = (tarifa.Total.AmountAfterTax / qtdDias).setScale(2); //*quantidade;
            System.debug('>>>>>>>>> valorMinimoDiario ' + valorMinimoDiario);

            Decimal fatorTotal = fatorCambio*ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal();
            for(Product2 produto : lstProduto) 
            {
                Decimal valorMaximoProduto = produto.Valor_Maximo__c * qtdDias;
                System.debug('>>>>>>>>> valorMaximoProduto ' + valorMaximoProduto);
                System.debug('>>>>>>>>> produto.Valor_Minimo__c ' + produto.Valor_Minimo__c);
                System.debug('>>>>>>>>> produto.Valor_Maximo__c ' + produto.Valor_Maximo__c);
                System.debug('>>>>>>>>> valorMinimoDiario >= produto.Valor_Minimo__c ' + (valorMinimoDiario >= produto.Valor_Minimo__c));
                System.debug('>>>>>>>>> valorMinimoDiario <= produto.Valor_Maximo__c ' + (valorMinimoDiario <= produto.Valor_Maximo__c));

                this.mapPontuacaoProduto.put(produto.Id, Integer.valueOf((produto.Valor_Maximo__c*fatorTotal).setScale(0)));

                if((valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c) || 
                (produto.productCode.equalsIgnoreCase('BLACKTRIPLO') && valorMinimoDiario > produto.Valor_Maximo__c)) 
                {
                    valorPontuacao += valorMaximoProduto*fatorTotal;
                    System.debug('>>>>>>>>> valorPontuacao ' + valorPontuacao);
                    break;        
                }
            }
        }
        return valorPontuacao;
    }    

    private static Map<String,List<Product2>> mapearProdutos()
    {
        List<Product2> listaProdutos = new ProductRepository().obterTodosProdutosValidos();
        Map<String, List<Product2>> mapProdutos = new Map<String, List<Product2>>();
        for(Product2 produto: listaProdutos)
        {
            String productCode = 'TRIPLO';
            if(produto.ProductCode.contains('DUPLO'))
            {
                productCode = 'DUPLO';
            }
            if(mapProdutos.containsKey(productCode))
            {
                mapProdutos.get(productCode).add(produto);
            }else
            {
                mapProdutos.put(productCode,new List<Product2>{produto});
            }
        } 
        return mapProdutos;
    }

    public class Entrada
    {
        public AlterarReservaOmnibeesUseCase.Entrada entradaUseCase {get; set;}
        public Integer diferencaPontuacao                           {get; set;}
        public List<Asset> ativosDevolvidos                         {get; set;}
        public Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas    {get; set;}
    }

    public class Output
    {
        public String msgAlteracao                                    {get; set;}
        public String msgErro                                         {get; set;}
        public Decimal pontuacao                                      {get; set;}
        public Integer diferencaPontuacao                             {get; set;}
        public List<Asset> ativosDevolvidos                           {get; set;}
        public Map<String, OmnibeesData.RoomRate> roomRatesGetBooking {get; set;}
        public Map<String, OmnibeesData.RoomRate> roomRatesGetAvail   {get; set;}
        public List<OmnibeesData.RoomRate> quartosDisponiveis         {get; set;}

        public Output()
        {
            this.quartosDisponiveis = new List<OmnibeesData.RoomRate>();
        }

        public void converterDa(AlterarReservaOmnibeesUseCase.Output resposta)
        {
            msgErro = resposta.msgErro;
            system.debug('resposta.msgErro: '+msgErro);
            system.debug('resposta.obterReservaResponse: '+JSON.serialize(resposta.obterReservaResponse));
            system.debug('resposta.disponibilidadeResponse: '+JSON.serialize(resposta.disponibilidadeResponse));
            if(String.isBlank(msgErro))
            {
                roomRatesGetBooking = mapearRoomRates(resposta.obterReservaResponse.obterRoomRates(), resposta.obterReservaResponse.obterGuestCountsType());
                roomRatesGetAvail = mapearRoomRates(resposta.disponibilidadeResponse.obterEstadiaEmQuartos()[0].obterRoomRates(), null);
                quartosDisponiveis = verificarQuartosDisponiveis(roomRatesGetBooking, roomRatesGetAvail);
            }
        }

        private Map<String, OmnibeesData.RoomRate> mapearRoomRates(List<OmnibeesData.RoomRate> roomRates, OmnibeesData.GuestCountsType guestCountsType)
        {
            Map<String, OmnibeesData.RoomRate> mapRoomRate = new Map<String, OmnibeesData.RoomRate>();
            for(OmnibeesData.RoomRate tarifa: roomRates)
            {
                mapRoomRate.put(getKeyMap(tarifa, guestCountsType), tarifa);
            }
            return mapRoomRate;
        }

        private List<OmnibeesData.RoomRate> verificarQuartosDisponiveis(Map<String, OmnibeesData.RoomRate> roomRatesGetBooking, 
                                                                        Map<String, OmnibeesData.RoomRate> roomRatesGetAvail)
        {
            List<OmnibeesData.RoomRate> quartosDisponiveis = new List<OmnibeesData.RoomRate>();
            system.debug('roomRatesGetBooking: '+roomRatesGetBooking.size());
            system.debug('roomRatesGetAvail: '+roomRatesGetAvail.size());
            system.debug('roomRatesGetBooking keyset: '+roomRatesGetBooking.keySet());

            for(OmnibeesData.RoomRate tarifa: roomRatesGetAvail.values())
            {
                system.debug('tarifa: '+getKeyMap(tarifa, null));

                if(roomRatesGetBooking.containsKey(getKeyMap(tarifa, null)))
                {
                    quartosDisponiveis.add(tarifa);
                }
            }

            return quartosDisponiveis;
        }
    }

    private static String getKeyMap(OmnibeesData.RoomRate tarifa, OmnibeesData.GuestCountsType guestCountsType)
    {
        Integer adulto = 0;
        Integer crianca = 0;
        system.debug('tarifa.RoomID: '+tarifa.RoomID);
        system.debug('tarifa.RatePlanID: '+tarifa.RatePlanID);
        system.debug('tarifa.TPA_Extensions: '+tarifa.TPA_Extensions);
        if(tarifa.TPA_Extensions != null)
        {
            OmnibeesData.OccupationFor ocupacao = tarifa.TPA_Extensions.OccupationFor;
            adulto = ocupacao.Adults;
            crianca = ocupacao.Childs;
        }else if(guestCountsType != null)
        {
            system.debug('guestCountsType: '+guestCountsType);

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