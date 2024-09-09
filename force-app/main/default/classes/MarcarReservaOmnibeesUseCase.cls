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
    private ProductRepository productRepository;
    
    private MarcarReservaOmnibeesFacade marcarReservaOmnibeesFacade;
    private ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;

    private Date dataDeCheckIn;
    private Date dataDeCheckOut;

    private String horarioDeCheckIn;
    private String horarioDeCheckOut;

    private Integer pontuacao;

    private Integer quantidadeParcelasComplemento;
    private Decimal valorTotalComplemento;
    private Date dataProximoVencimento;

    Account conta;

    private static void marcarAtivosComoReservados(Id idDoResgate, List<Asset> ativos) {

        for(Asset ativo : ativos) 
        {
            ativo.Status = 'Reservado';
            ativo.Resgate__c = idDoResgate;
            ativo.Data_de_Utilizacao__c = Date.today();
        }
    }

    public void definirProdutoAssinaturaVindiCallout(ProdutoAssinaturaVindiCallout callout) {
        this.produtoAssinaturaVindiCallout = callout;
    }

    public void definirQuantidadeParcelasComplemento(Integer qtd) {
        this.quantidadeParcelasComplemento = qtd;
    }

    public void definirValorTotalComplemento(Decimal valor) {
        this.valorTotalComplemento = valor;
    }

    public void definirDataProximoVencimento(Date data) {
        this.dataProximoVencimento = data;
    }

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

    public void definirProductRepository(ProductRepository repo) {
        this.productRepository = repo;
    }

    public void definirMarcarReservaOmnibeesFacade(MarcarReservaOmnibeesFacade marcarReservaOmnibeesFacade) {
        this.marcarReservaOmnibeesFacade = marcarReservaOmnibeesFacade;
    }

    public void executar(Input entrada) {        
        Case caso;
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

        List<Asset> ativos = obterAtivos(entrada.obterAssinaturasAtivas());

        checarConsistenciaDeObjetos(conta, ativos);

        String nomeDoHospedePrincipal = conta.Name;

        List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos = entrada.obterHospedesDosQuartos();

        MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeInput entradaMarcarReservaOmnibeesFacade = criarEntradaMarcarReservaOmnibeesFacade(
            entrada,
            nomeDoHospedePrincipal,
            hospedesNomeadosDosQuartos
        );
        
        MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeOutput saidaMarcarReservaOmnibeesFacade = marcarReservaOmnibeesFacade.marcar(entradaMarcarReservaOmnibeesFacade);

        String productItemIdComplemento = gerarComplementoDeReservaVindi();
        
        mapaDeIds.put('Caso', idDoCaso);
        mapaDeIds.put('Conta', conta.Id);
        mapaDeIds.put('Hotel', hotel.Id);
        mapaDeIds.put('UniqueId', entradaMarcarReservaOmnibeesFacade.obterUniqueID());

        Resgate__c resgate = criarResgate(mapaDeIds,saidaMarcarReservaOmnibeesFacade);
        resgate.DataProximoVencimento__c = this.dataProximoVencimento;
        resgate.IdVindiComplemento__c = productItemIdComplemento;

        if (this.valorTotalComplemento != null && this.valorTotalComplemento > 0) {
            resgate.QuantidadeParcelasComplemento__c = this.quantidadeParcelasComplemento;
            resgate.ValorComplemento__c = this.valorTotalComplemento;

            Decimal margemComplemento = ParametrosReserva__mdt.getInstance('ComplementoReserva').Margem__c;
            margemComplemento = 1 + (margemComplemento / 100);
            resgate.ValorComplementoSemMargem__c = (this.valorTotalComplemento / margemComplemento).setScale(2);
        }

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

        if(conta.Marcacao_De_Reserva_Em_Processamento__c)
        {
            conta.Marcacao_De_Reserva_Em_Processamento__c = false;
            new AccountRepository().atualizar(conta);
        }

        enviarVoucher(resgate.Id);

        // gera evento de plataforma para criar invoice de complemento no SAP
        if (resgate.ValorComplemento__c != null) {
            GerarInvoiceComplementoReserva__e event = new GerarInvoiceComplementoReserva__e();
            event.ResgateId__c = resgate.Id;
            EventBus.publish(event);
        }
    }

    private String gerarComplementoDeReservaVindi() {        
        String productItemIdComplemento;

        try {
            if (this.quantidadeParcelasComplemento != null && this.quantidadeParcelasComplemento > 0) {
                Decimal valorUnidade = (this.valorTotalComplemento / this.quantidadeParcelasComplemento).setScale(2, RoundingMode.DOWN);

                ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
                pricingSchema.price = valorUnidade;
                pricingSchema.schema_type = 'per_unit';
        
                ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
                productItem.product_id = Integer.valueOf(this.productRepository.obterPorProductCode('COMPLEMENTO_RESERVA')?.IdVindi__c);
                productItem.subscription_id = Integer.valueOf(this.conta.Id_Assinatura_Vindi__c);
                productItem.cycles = this.quantidadeParcelasComplemento;
                productItem.quantity = 1;
                productItem.status = 'active';
                productItem.pricing_schema = pricingSchema;
        
                productItemIdComplemento = this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem).product_item.id;
            }
        } catch (Exception ex) {
            new Log().excecao(ex, this.conta);
        }

        return productItemIdComplemento;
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

    private User obterUsuarioAtual(){
        Id idDoUsuarioAtual = System.UserInfo.getUserId();

        return usuarioRepository.obterUsuarioComConta(idDoUsuarioAtual);
    }

    /**
     * BugFix 7940 - Realizando checagem de consistência dos objetos que fazem parte da reserva para evitar bug do resgate ser criado utilizando ativos de outra conta.
     * Cenário encontrado houve redirecionamento de 2 sessões de usuário para o mesmo IP, não sabemos se isso interferiu no UserInfo.getUserId() nativo do SF.
     * Autor: Leonardo Barão
     * Data: 23/07/2024
    */
    private void checarConsistenciaDeObjetos(Account conta, List<Asset> ativos) {
        for (Asset at : ativos) {
            if (conta.Id == at.AccountId && 
                conta.Id == at.SBQQ__CurrentSubscription__r.SBQQ__Account__c &&
                at.SBQQ__CurrentSubscription__r.SBQQ__Account__c == at.AccountId) { continue; }
            
            throw new MarcarReservaOmnibeesUseCaseException(
                String.format('Ocorreu uma inconsistência de informações na marcação da reserva. AccountId: {0}, Ativo.AccountId: {1}, Ativo.Assinatura.AccountId: {2}',
                                new List<String> { conta.Id, at.AccountId, at.SBQQ__CurrentSubscription__r.SBQQ__Account__c}));
        }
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

    private Resgate__c criarResgate(Map<String,String> mapaDeIds, MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeOutput saidaMarcarReservaOmnibeesFacade) 
    {        
        ResgateFactory.CriarResgateInput entradaCriarResgate = new ResgateFactory.CriarResgateInput();

        entradaCriarResgate.definirStatusComoConfirmado();
        entradaCriarResgate.definirTipoDeRegistroComoResgate();
        entradaCriarResgate.definirIdDoCaso(mapaDeIds.get('Caso'));
        entradaCriarResgate.definiridDaConta(mapaDeIds.get('Conta'));
        entradaCriarResgate.definirNumeroDaReserva(saidaMarcarReservaOmnibeesFacade.obterNumeroDaReserva());
		entradaCriarResgate.definirUniqueID(String.valueOf(mapaDeIds.get('UniqueId')));
        entradaCriarResgate.definirDataCancelamentoGratis(saidaMarcarReservaOmnibeesFacade.obterDataCancelamentoGratis());
        entradaCriarResgate.definirDataDeCheckIn(dataDeCheckIn, horarioDeCheckIn);
        entradaCriarResgate.definirDataDeCheckOut(dataDeCheckOut, horarioDeCheckOut);
        entradaCriarResgate.definirIdDaAdministracaoHotelaria(mapaDeIds.get('Hotel'));
        entradaCriarResgate.definirValor(saidaMarcarReservaOmnibeesFacade.obterValor());                                        

        return resgateFactory.criarResgate(entradaCriarResgate);
    }

    private List<Item_de_Resgate__c> criarItemDeResgate(Id idDoResgate, MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeOutput saidaMarcarReservaOmnibeesFacade) {              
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
            entradaCriarItemDeResgate.definirPoliticaDeCancelamento(itemDeResgate.obterPoliticaDeCancelamento());
            entradaCriarItemDeResgate.definirRegimeDeAlimentacao(itemDeResgate.obterRegimeDeAlimentacao());
            entradaCriarItemDeResgate.definirExtrasIncluidos(itemDeResgate.obterExtrasIncluidos());
            entradaCriarItemDeResgate.definirValor(itemDeResgate.obterValor());
            
            lstItemDeResgate.add(entradaCriarItemDeResgate);            
        }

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
                entradaCriarHospede.definirTipoRegistroReserva();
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
                entradaCriarHospede.definirTipoRegistroReserva();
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

    public class Input {
        private Id idDoCaso;

        private Integer codigoDoHotel;

        private Date dataDeCheckIn;
        private Date dataDeCheckOut;
        
        private List<HospedesNomeadosOmnibees> hospedesDosQuartos;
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

        public void definirHospedesDosQuartos(List<HospedesNomeadosOmnibees> hospedesDosQuartos) {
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

        public List<HospedesNomeadosOmnibees> obterHospedesDosQuartos(){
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