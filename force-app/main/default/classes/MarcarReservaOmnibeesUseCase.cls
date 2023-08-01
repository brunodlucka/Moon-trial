public class MarcarReservaOmnibeesUseCase 
{
    private ResgateFactory resgateFactory;
    private HospedeFactory hospedeFactory;
    private UserRepository usuarioRepository;
    private CaseRepository casoRepository;
    private AssetRepository ativoRepository;
    private ResgateRepository resgateRepository;
    private HospedeRepository hospedeRepository;
    private AdministracaoHotelariaRepository administracaoHotelariaRepository;
    
    private MarcarReservaOmnibeesFacade marcarReservaOmnibeesFacade;

    private Date dataDeCheckIn;
    private Date dataDeCheckOut;

    private String horarioDeCheckIn;
    private String horarioDeCheckOut;

    private Integer pontuacao;

    // @TestVisible
    // private static Integer calcularQuantidadeDeDiarias(Date dataDeCheckIn, Date dataDeCheckOut) {
    //     return dataDeCheckIn.daysBetween(dataDeCheckOut);
    // }

    private static void marcarAtivosComoReservados(Id idDoResgate, List<Asset> ativos) {

        for(Asset ativo : ativos) 
        {
            ativo.Status = 'Reservado';
            ativo.Resgate__c = idDoResgate;
            ativo.Data_de_Utilizacao__c = Date.today();
        }
    }

    /***********************************************/
    /*   US 2392213 - Daniel Fehnle - 18/08/2022   */
    /***********************************************/     

    public void definirHorarioDeCheckIn(String horarioDeCheckIn) {
        this.horarioDeCheckIn = horarioDeCheckIn;
    }
    
    public void definirHorarioDeCheckOut(String horarioDeCheckOut) {
        this.horarioDeCheckOut = horarioDeCheckOut;
    }
    
    public void definirDataDeCheckIn(Date dataDeCheckIn) {
        this.dataDeCheckIn = dataDeCheckIn;
    }
    
    public void definirDataDeCheckOut(Date dataDeCheckOut) {
        this.dataDeCheckOut = dataDeCheckOut;
    }

    public void definirPontuacao(Integer pontuacao) {
        this.pontuacao = pontuacao;
    }    

    /***********************************************/
    /* Fim US 2392213 - Daniel Fehnle - 18/08/2022 */
    /***********************************************/ 

    public void definirResgateFactory(ResgateFactory resgateFactory) {
        this.resgateFactory = resgateFactory;
    }

    public void definirHospedeFactory(HospedeFactory hospedeFactory) {
        this.hospedeFactory = hospedeFactory;
    }

    public void definirUsuarioRepository(UserRepository usuarioRepository) {
        this.usuarioRepository = usuarioRepository;
    }

    public void definirCasoRepository(CaseRepository casoRepository) {
        this.casoRepository = casoRepository;
    }

    public void definirAtivoRepository(AssetRepository ativoRepository) {
        this.ativoRepository = ativoRepository;
    }    

    public void definirResgateRepository(ResgateRepository resgateRepository) {
        this.resgateRepository = resgateRepository;
    }

    public void definirHospedeRepository(HospedeRepository hospedeRepository) {
        this.hospedeRepository = hospedeRepository;
    }    

    public void definirAdministracaoHotelariaRepository(AdministracaoHotelariaRepository administracaoHotelariaRepository) {
        this.administracaoHotelariaRepository = administracaoHotelariaRepository;
    }    

    public void definirMarcarReservaOmnibeesFacade(MarcarReservaOmnibeesFacade marcarReservaOmnibeesFacade) {
        this.marcarReservaOmnibeesFacade = marcarReservaOmnibeesFacade;
    }

    public void executar(Input entrada) {
        /*
         Integer quantidadeDeQuartosEscolhidos = entrada.obterQuartosTarifados().size();
         Integer quantidadeDeConfiguracaoDeHospedes = entrada.obterHospedesDosQuartos().size();

         if(quantidadeDeQuartosEscolhidos > quantidadeDeConfiguracaoDeHospedes) {
             throw new MarcarReservaOmnibeesUseCaseException('A quantidade de quartos selecionados é superior à quantidade de quartos escolhidos na configuração de hóspedes.');
         }

         if(quantidadeDeQuartosEscolhidos < quantidadeDeConfiguracaoDeHospedes) {
             throw new MarcarReservaOmnibeesUseCaseException('A quantidade de quartos selecionados é inferior à quantidade de quartos escolhidos na configuração de hóspedes.');
         }
        */
		system.debug('kaiser-entrada: '+ JSON.serialize(entrada));
        
        Case caso;
        Account conta;
        User usuario;
        Map<String, String> mapaDeIds = new Map<String,String>();
        Id idDoCaso = entrada.obterIdDoCaso();

        if(idDoCaso == null) {
            usuario = obterUsuarioAtual();

            Account contaDoUsuario = usuario.Account;

            if(contaDoUsuario == null) {
                throw new MarcarReservaOmnibeesUseCaseException('Não foi possível encontrar uma conta associada ao usuário');
            }

            conta = contaDoUsuario;
        } else {
            caso = obterCaso(idDoCaso);
            Account contaDoCaso = caso.Account;
			System.debug('ContaDoCaso-->' + contaDoCaso);
            if(contaDoCaso == null) {
                throw new MarcarReservaOmnibeesUseCaseException('Não foi possível encontrar uma conta associada ao caso');
            }

            conta = contaDoCaso;
        }

        Administracao_Hotelaria__c hotel = obterHotel(entrada.obterCodigoDoHotel());

        // Integer quantidadeDeDiarias = calcularQuantidadeDeDiarias(
        //     entrada.obterDataDeCheckIn(),
        //     entrada.obterDataDeCheckOut()
        // );

        // List<Asset> ativos = obterAtivos(
        //     quantidadeDeDiarias,
        //     conta
        // );

        List<Asset> ativos = obterAtivos(entrada.obterAssinaturasAtivas());

        String nomeDoHospedePrincipal = conta.Name;

        List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos = criarHospedesNomeados(
            nomeDoHospedePrincipal,
            entrada.obterHospedesDosQuartos()
        );

        MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeInput entradaMarcarReservaOmnibeesFacade = criarEntradaMarcarReservaOmnibeesFacade(
            entrada,
            nomeDoHospedePrincipal,
            hospedesNomeadosDosQuartos
        );
        
        MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeOutput saidaMarcarReservaOmnibeesFacade = marcarReservaOmnibeesFacade.marcar(entradaMarcarReservaOmnibeesFacade);

        system.debug('KAISER-saidaMarcarReservaOmnibeesFacade:'+JSON.SerializePretty(saidaMarcarReservaOmnibeesFacade));
        
        mapaDeIds.put('Caso', idDoCaso);
        mapaDeIds.put('Conta', conta.Id);
        mapaDeIds.put('Hotel', hotel.Id);
        mapaDeIds.put('UniqueId', entradaMarcarReservaOmnibeesFacade.obterUniqueID());

        Resgate__c resgate = criarResgate(mapaDeIds,saidaMarcarReservaOmnibeesFacade);
        resgateRepository.cadastrar(resgate);

        List<Item_de_Resgate__c> lstItemDeResgate = criarItemDeResgate(resgate.Id, saidaMarcarReservaOmnibeesFacade);
        resgateRepository.cadastrar(lstItemDeResgate);

        Map<String, Item_de_Resgate__c> mapItemResgate = new Map<String,Item_de_Resgate__c>();
        Integer quartoAtual = 1;
        for(Item_de_Resgate__c itemResgate: lstItemDeResgate)
        {
            mapItemResgate.put(itemResgate.Resgate__c + '_' + String.valueOf(quartoAtual), itemResgate);
            quartoAtual += 1;
        }

        marcarAtivosComoReservados(resgate.Id, ativos);
        ativoRepository.atualizar(ativos);

        List<Hospede__c> hospedes = criarHospedes(resgate.Id, mapItemResgate, hospedesNomeadosDosQuartos);
        hospedeRepository.inserir(hospedes);

        if(caso != null) 
        {
            caso.Status = 'Finalizado';
            casoRepository.atualizar(caso);
        }

        //DEFECT 2417445 - Marcação Duplicada - Daniel Fehnle 22/08/2022
        if(conta.Marcacao_De_Reserva_Em_Processamento__c)
        {
            conta.Marcacao_De_Reserva_Em_Processamento__c = false;
            new AccountRepository().atualizar(conta);
        }
        //Fim DEFECT 2417445 - Marcação Duplicada - Daniel Fehnle 22/08/2022

        // US 2399234 - PDF Voucher de reserva - Gabriel Oliveira - 23/08/2022
        enviarVoucher(resgate.Id);
    }

    @future(callout=true)
    public static void enviarVoucher(Id resgateId) {
        try {
            ResgateRepository resgateRepo = new ResgateRepository();
            Resgate__c resgate = resgateRepo.obterPorId(resgateId);
            Boolean enviadoComSucesso = new EmailDeVoucherDeReserva(new ResgateWrapper(resgate)).enviar();
            System.debug('enviado com suceesso >'+enviadoComSucesso);
            if(enviadoComSucesso) {
                resgate.Data_de_envio_do_voucher__c = Datetime.now();
                resgateRepo.atualizar(resgate);
            }
        }
        catch (Exception ex) {
            new Log().excecao(ex);
        }
    }
    // Fim US 2399234 - PDF Voucher de reserva - Gabriel Oliveira - 23/08/2022

    private User obterUsuarioAtual(){
        Id idDoUsuarioAtual = System.UserInfo.getUserId();

        return usuarioRepository.obterUsuarioComConta(idDoUsuarioAtual);
    }

    private MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeInput criarEntradaMarcarReservaOmnibeesFacade(
        Input entrada,
        String nomeDoHospedePrincipal,
        List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos
    ) {
        MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeInput entradaMarcarReservaOmnibeesFacade = new MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeInput();

        entradaMarcarReservaOmnibeesFacade.definirCodigoDoHotel(entrada.obterCodigoDoHotel());
        entradaMarcarReservaOmnibeesFacade.definirDataDeCheckIn(entrada.obterDataDeCheckIn());
        entradaMarcarReservaOmnibeesFacade.definirDataDeCheckOut(entrada.obterDataDeCheckOut());
        entradaMarcarReservaOmnibeesFacade.definirHospedesDosQuartos(entrada.obterHospedesDosQuartos());
        entradaMarcarReservaOmnibeesFacade.definirQuartosTarifados(entrada.obterQuartosTarifados());
        entradaMarcarReservaOmnibeesFacade.definirHospedesNomeadosDosQuartos(hospedesNomeadosDosQuartos);
 		entradaMarcarReservaOmnibeesFacade.definirUniqueID(gerarUniqueID());
        return entradaMarcarReservaOmnibeesFacade;
    }
    
    private String gerarUniqueID() {
        String tokenString = String.valueOf(Integer.valueOf(Math.random() * 1000000));
        tokenString = tokenString.length() < 6 ? tokenString + '0' : tokenString;
        return tokenString;
    }

    private List<HospedesNomeadosOmnibees> criarHospedesNomeados(
        String nomeDoHospedePrincipal,
        List<HospedesOmnibees> hospedesDosQuartos
    ) {
        List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos = new List<HospedesNomeadosOmnibees>();

        Integer adultoAtual = 1;
        Integer criancaAtual = 1;

        for(Integer indiceHospedesDoQuarto = 0; indiceHospedesDoQuarto < hospedesDosQuartos.size(); indiceHospedesDoQuarto++) {
            HospedesOmnibees hospedesDoQuarto = hospedesDosQuartos[indiceHospedesDoQuarto];

            List<AdultoNomeadoOmnibees> adultosNomeados = new List<AdultoNomeadoOmnibees>();

            for(Integer indiceAdulto = 0; indiceAdulto < hospedesDoQuarto.getAdultos(); indiceAdulto++) {
                AdultoNomeadoOmnibees adultoNomeado = new AdultoNomeadoOmnibees();

                if(indiceHospedesDoQuarto == 0 && indiceAdulto == 0) {
                    adultoNomeado.definirPrincipal(true);
                    adultoNomeado.definirNome(nomeDoHospedePrincipal);
                } else {
                    String nomeDoAdulto = 'Adulto ' + adultoAtual;
                    
                    adultoNomeado.definirPrincipal(false);
                    adultoNomeado.definirNome(nomeDoAdulto);

                    adultoAtual += 1;
                }
                
                adultosNomeados.add(adultoNomeado);
            }

            List<CriancaNomeadaOmnibees> criancasNomeadas = new List<CriancaNomeadaOmnibees>();

            for(CriancaOmnibees crianca : hospedesDoQuarto.getCriancas()) {
                CriancaNomeadaOmnibees criancaNomeada = new CriancaNomeadaOmnibees();

                String nomeDaCrianca = 'Criança ' + criancaAtual;

                criancaNomeada.definirNome(nomeDaCrianca);
                criancaNomeada.definirIdade(crianca.getIdade());

                criancaAtual += 1;

                criancasNomeadas.add(criancaNomeada);
            }

            HospedesNomeadosOmnibees hospedesNomeadosDoQuarto  =new HospedesNomeadosOmnibees();
            
            hospedesNomeadosDoQuarto.definirAdultos(adultosNomeados);
            hospedesNomeadosDoQuarto.definirCriancas(criancasNomeadas);

            hospedesNomeadosDosQuartos.add(hospedesNomeadosDoQuarto);
        }

        System.assertEquals(hospedesNomeadosDosQuartos.size(), hospedesDosQuartos.size());

        return hospedesNomeadosDosQuartos;
    }

    private Resgate__c criarResgate(Map<String,String> mapaDeIds, MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeOutput saidaMarcarReservaOmnibeesFacade) 
    {        
        ResgateFactory.CriarResgateInput entradaCriarResgate = new ResgateFactory.CriarResgateInput();

        entradaCriarResgate.definirStatusComoConfirmado();
        entradaCriarResgate.definirTipoDeRegistroComoResgate();

        entradaCriarResgate.definirIdDoCaso(mapaDeIds.get('Caso'));
        entradaCriarResgate.definiridDaConta(mapaDeIds.get('Conta'));
        entradaCriarResgate.definirNumeroDaReserva(saidaMarcarReservaOmnibeesFacade.obterNumeroDaReserva());
		entradaCriarResgate.definirUniqueID(String.valueOf(mapaDeIds.get('UniqueId')));
        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/ 

        entradaCriarResgate.definirDataCancelamentoGratis(saidaMarcarReservaOmnibeesFacade.obterDataCancelamentoGratis());
        entradaCriarResgate.definirDataDeCheckIn(dataDeCheckIn, horarioDeCheckIn);
        entradaCriarResgate.definirDataDeCheckOut(dataDeCheckOut, horarioDeCheckOut);
        entradaCriarResgate.definirIdDaAdministracaoHotelaria(mapaDeIds.get('Hotel'));
        // entradaCriarResgate.definirPontuacaoDaReserva(saidaMarcarReservaOmnibeesFacade.obterValor());
        entradaCriarResgate.definirValor(saidaMarcarReservaOmnibeesFacade.obterValor());
        // entradaCriarResgate.definirValorDaReserva(saidaMarcarReservaOmnibeesFacade.obterValorDaReserva());

        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/

        //US 2432396 - Daniel Fehnle - 20/09/2022 
        entradaCriarResgate.definirPontuacaoDaReserva(pontuacao);                                               
        //Fim US 2432396 - Daniel Fehnle - 20/09/2022 

        return resgateFactory.criarResgate(entradaCriarResgate);
    }

    private List<Item_de_Resgate__c> criarItemDeResgate(Id idDoResgate, MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeOutput saidaMarcarReservaOmnibeesFacade) 
    {        
        /***********************************************/
        /*   US 2392213 - Daniel Fehnle - 17/08/2022   */
        /***********************************************/         
        List<ResgateFactory.CriarItemDeResgateInput> lstItemDeResgate = new List<ResgateFactory.CriarItemDeResgateInput>();

        for(marcarReservaOmnibeesFacade.ItemDeResgateOutput itemDeResgate: saidaMarcarReservaOmnibeesFacade.obterListaItemResgate())
        {
            ResgateFactory.CriarItemDeResgateInput entradaCriarItemDeResgate = new ResgateFactory.CriarItemDeResgateInput();
            
            entradaCriarItemDeResgate.definirTipoDeRegistroComoHotelReservaClubeMontreal();
            entradaCriarItemDeResgate.definirRoomId(itemDeResgate.obterIdDoQuarto());
            entradaCriarItemDeResgate.definirQuantidadeQuartos(itemDeResgate.obterQuantidadeQuartos());
            entradaCriarItemDeResgate.definirIdDoResgate(idDoResgate);
            entradaCriarItemDeResgate.definirItemComoHospedagem();
            entradaCriarItemDeResgate.definirNomeDoQuarto(itemDeResgate.obterNomeDoQuarto());
            entradaCriarItemDeResgate.definirDescricaoDoQuarto(itemDeResgate.obterDescricaoDoQuarto());
            entradaCriarItemDeResgate.definirPoliticaDeCancelamento(itemDeResgate.obterPoliticaDeCancelamento());	//DEFEITO 2431555 - Kaiser - 30/08/2022
            entradaCriarItemDeResgate.definirRegimeDeAlimentacao(itemDeResgate.obterRegimeDeAlimentacao());	//DEFEITO 2431555 - Kaiser - 30/08/2022
            entradaCriarItemDeResgate.definirExtrasIncluidos(itemDeResgate.obterExtrasIncluidos());
            entradaCriarItemDeResgate.definirIndexNumber(itemDeResgate.obterIndexNumber());
            entradaCriarItemDeResgate.definirValorConvertido(itemDeResgate.obterValorConvertido());
            
            lstItemDeResgate.add(entradaCriarItemDeResgate);

		System.debug('itemDeResgate.obterRegimeDeAlimentacao(): + itemDeResgate.obterRegimeDeAlimentacao()');
            
        }

        /***********************************************/
        /* Fim US 2392213 - Daniel Fehnle - 17/08/2022 */
        /***********************************************/

        // entradaCriarItemDeResgate.definirIdDaAdministracaoHotelaria(idDoHotel);
        // entradaCriarItemDeResgate.definirDataDeCheckIn(dataDoCheckIn);
        // entradaCriarItemDeResgate.definirDataDeCheckOut(dataDoCheckOut);

        return resgateFactory.criarItemDeResgate(lstItemDeResgate);
    }

    private List<Hospede__c> criarHospedes(Id idDoResgate, Map<String, Item_de_Resgate__c> mapItemResgate, List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos) 
    {
        List<HospedeFactory.CriarHospedeInput> entradasCriarHospede = new List<HospedeFactory.CriarHospedeInput>();

        Integer quartoAtual = 1;

        for(HospedesNomeadosOmnibees hospedesNomeadosDoQuarto : hospedesNomeadosDosQuartos) 
        {
            String idItemResgate = idDoResgate + '_' + String.valueOf(quartoAtual);
            Item_de_Resgate__c item = new Item_de_Resgate__c();
            if(mapItemResgate.containsKey(idItemResgate))
            {
                item = mapItemResgate.get(idItemResgate);
            }

            for(AdultoNomeadoOmnibees adultoNomeado : hospedesNomeadosDoQuarto.obterAdultos()) 
            {
                HospedeFactory.CriarHospedeInput entradaCriarHospede = new HospedeFactory.CriarHospedeInput();

                entradaCriarHospede.definirTipoComoAdulto();
                entradaCriarHospede.definirQuarto(quartoAtual);
                entradaCriarHospede.definirIdDoResgate(idDoResgate);
                entradaCriarHospede.definirNomeDoHospede(adultoNomeado.obterNome());
                entradaCriarHospede.definirIdQuartoItemResgate(item.Id);
                entradaCriarHospede.definirTipoRegistroReserva();  // tipo registro reserva -- Kaiser
                entradasCriarHospede.add(entradaCriarHospede);
            }

            for(CriancaNomeadaOmnibees criancaNomeada : hospedesNomeadosDoQuarto.obterCriancas()) 
            {
                HospedeFactory.CriarHospedeInput entradaCriarHospede = new HospedeFactory.CriarHospedeInput();

                entradaCriarHospede.definirTipoComoCrianca();
                entradaCriarHospede.definirQuarto(quartoAtual);
                entradaCriarHospede.definirIdDoResgate(idDoResgate);
                entradaCriarHospede.definirIdade(criancaNomeada.obterIdade());
                entradaCriarHospede.definirNomeDoHospede(criancaNomeada.obterNome());
                entradaCriarHospede.definirIdQuartoItemResgate(item.Id);               
                entradaCriarHospede.definirTipoRegistroReserva();  // tipo registro reserva -- Kaiser
                entradasCriarHospede.add(entradaCriarHospede);
            }

            quartoAtual += 1;
        }

        List<Hospede__c> hospedes = new List<Hospede__c>();
        
        for(HospedeFactory.CriarHospedeInput entradaCriarHospede : entradasCriarHospede) {
            Hospede__c hospede = hospedeFactory.criarHospede(entradaCriarHospede);

            hospedes.add(hospede);
        }

        return hospedes;
    }

    private Administracao_Hotelaria__c obterHotel(Integer codigoDoHotel) {
        try {
            return administracaoHotelariaRepository.obterPorCodigoDoHotel(codigoDoHotel);
        } catch(QueryException ex) {
            throw new MarcarReservaOmnibeesUseCaseException('O hotel `' + codigoDoHotel + '` não pôde ser encontrado: ' + ex.getMessage(), ex);
        }
    }

    private Case obterCaso(Id idDoCaso) {
        Case caso = casoRepository.obterPorId(idDoCaso);

        if(caso == null) {
            throw new MarcarReservaOmnibeesUseCaseException('O caso `' + idDoCaso + '` não foi encontrado.');
        }

        return caso;
    }

    /***********************************************/
    /*   US 2392213 - Daniel Fehnle - 23/08/2022   */
    /***********************************************/  

    // private List<Asset> obterAtivos(Integer quantidadeDeDiarias, Account conta) {
    //     List<Asset> ativos = ativoRepository.obterDisponiveisPorContaComLimite(conta.Id, quantidadeDeDiarias);

    //     Integer quantidadeDeAtivos = ativos.size();

    //     if(quantidadeDeDiarias != quantidadeDeAtivos) {
    //         throw new MarcarReservaOmnibeesUseCaseException('Deve existir pelo menos ' + quantidadeDeDiarias + ' ativo(s) para a conta `' + conta.Name + '`.');
    //     }

    //     return ativos;
    // }

    // Defect 2436436 - Ajuste: Botão confirmar reserva - Erro na baixa dos ativos selecionados - Gabriel Oliveira - 31/08/2022
    private List<Asset> obterAtivos(Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas) {
        List<Asset> lstAtivos = new List<Asset>();
        System.debug('Map Assinaturas Ativas >>' + mapAssinaturasAtivas);
        Map<SubscriptionOmnibees, List<Asset>> mapaDeListaDeAtivosPorAssinatura = montarMapaDeListaDeAtivosPorAssinatura(mapAssinaturasAtivas);

        for(SubscriptionOmnibees assinatura : mapaDeListaDeAtivosPorAssinatura.keySet()) {
            List<Asset> todosAtivosDeUmaAssinatura = mapaDeListaDeAtivosPorAssinatura.get(assinatura);
            Integer qtdDiariasUtilizadasDeUmaAssinatura = assinatura.diariasSelecionadas;

            Integer ativosAdicionados = 0;
            for(Asset ativo : todosAtivosDeUmaAssinatura) {
                if(ativosAdicionados < qtdDiariasUtilizadasDeUmaAssinatura) {
                    lstAtivos.add(ativo);
                    ativosAdicionados++;
                }
            }
        }
        return lstAtivos;
    }

    private Map<SubscriptionOmnibees, List<Asset>> montarMapaDeListaDeAtivosPorAssinatura(Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas) {
        List<Asset> ativosDisponiveisDasAssinaturas = this.ativoRepository.obterDisponiveisPorAssinatura(mapAssinaturasAtivas.keySet(), dataDeCheckIn);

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
    // Fim - Defect 2436436 - Ajuste: Botão confirmar reserva - Erro na baixa dos ativos selecionados - Gabriel Oliveira - 31/08/2022
    
    /***********************************************/
    /* Fim US 2392213 - Daniel Fehnle - 23/08/2022 */
    /***********************************************/   

    public class Input {
        private Id idDoCaso;

        private Integer codigoDoHotel;

        private Date dataDeCheckIn;
        private Date dataDeCheckOut;
        
        private List<HospedesOmnibees> hospedesDosQuartos;
        private List<QuartoTarifadoOmnibees> quartosTarifados;
        private Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas;

        public void definirIdDoCaso(Id idDoCaso) {
            this.idDoCaso = idDoCaso;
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

        public void definirQuartosTarifados(List<QuartoTarifadoOmnibees> quartosTarifados) {
            this.quartosTarifados = quartosTarifados;
        }

        public void definirMapaAssinaturasAtivas(Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas) {
            this.mapAssinaturasAtivas = mapAssinaturasAtivas;
        }
        
        public Id obterIdDoCaso(){
            return idDoCaso;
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

        public List<QuartoTarifadoOmnibees> obterQuartosTarifados(){
            return quartosTarifados;
        }

        public Map<Id,SubscriptionOmnibees> obterAssinaturasAtivas(){
            return mapAssinaturasAtivas;
        }        
    }

    public class MarcarReservaOmnibeesUseCaseException extends Exception {}
}