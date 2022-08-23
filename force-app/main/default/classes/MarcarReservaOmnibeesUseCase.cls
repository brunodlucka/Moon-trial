public class MarcarReservaOmnibeesUseCase {
    private ResgateFactory resgateFactory;
    private HospedeFactory hospedeFactory;

    private UserRepository usuarioRepository;
    private CaseRepository casoRepository;
    private AssetRepository ativoRepository;
    private ResgateRepository resgateRepository;
    private HospedeRepository hospedeRepository;
    private AdministracaoHotelariaRepository administracaoHotelariaRepository;
    
    private MarcarReservaOmnibeesFacade marcarReservaOmnibeesFacade;

    @TestVisible
    private static Integer calcularQuantidadeDeDiarias (Date dataDeCheckIn, Date dataDeCheckOut) {
        return dataDeCheckIn.daysBetween(dataDeCheckOut);
    }

    private static void marcarAtivosComoReservados (Id idDoResgate, List<Asset> ativos) {
        Date dataDeHoje = Date.today();

        for (Asset ativo : ativos) {
            ativo.Status = 'Reservado';
            ativo.Resgate__c = idDoResgate;
            ativo.Data_de_Utilizacao__c = dataDeHoje;
        }
    }
    
    private static void finalizarCaso (Case caso) {
        caso.Status = 'Finalizado';
    }

    public void definirResgateFactory (ResgateFactory resgateFactory) {
        this.resgateFactory = resgateFactory;
    }

    public void definirHospedeFactory (HospedeFactory hospedeFactory) {
        this.hospedeFactory = hospedeFactory;
    }

    public void definirUsuarioRepository (UserRepository usuarioRepository) {
        this.usuarioRepository = usuarioRepository;
    }

    public void definirCasoRepository (CaseRepository casoRepository) {
        this.casoRepository = casoRepository;
    }

    public void definirAtivoRepository (AssetRepository ativoRepository) {
        this.ativoRepository = ativoRepository;
    }    

    public void definirResgateRepository (ResgateRepository resgateRepository) {
        this.resgateRepository = resgateRepository;
    }

    public void definirHospedeRepository (HospedeRepository hospedeRepository) {
        this.hospedeRepository = hospedeRepository;
    }    

    public void definirAdministracaoHotelariaRepository (AdministracaoHotelariaRepository administracaoHotelariaRepository) {
        this.administracaoHotelariaRepository = administracaoHotelariaRepository;
    }    

    public void definirMarcarReservaOmnibeesFacade (MarcarReservaOmnibeesFacade marcarReservaOmnibeesFacade) {
        this.marcarReservaOmnibeesFacade = marcarReservaOmnibeesFacade;
    }

    public void executar (Input entrada) {
        Integer quantidadeDeQuartosEscolhidos = entrada.obterQuartosTarifados().size();
        Integer quantidadeDeConfiguracaoDeHospedes = entrada.obterHospedesDosQuartos().size();

        if (quantidadeDeQuartosEscolhidos > quantidadeDeConfiguracaoDeHospedes) {
            throw new MarcarReservaOmnibeesUseCaseException('A quantidade de quartos selecionados é superior à quantidade de quartos escolhidos na configuração de hóspedes.');
        }

        if (quantidadeDeQuartosEscolhidos < quantidadeDeConfiguracaoDeHospedes) {
            throw new MarcarReservaOmnibeesUseCaseException('A quantidade de quartos selecionados é inferior à quantidade de quartos escolhidos na configuração de hóspedes.');
        }

        Case caso;
        Account conta;
        User usuario;

        Id idDoCaso = entrada.obterIdDoCaso();

        if (idDoCaso == null) {
            usuario = obterUsuarioAtual();

            Account contaDoUsuario = usuario.Account;

            if (contaDoUsuario == null) {
                throw new MarcarReservaOmnibeesUseCaseException('Não foi possível encontrar uma conta associada ao usuário');
            }

            conta = contaDoUsuario;
        } else {
            caso = obterCaso(idDoCaso);
            Account contaDoCaso = caso.Account;
			System.debug('ContaDoCaso-->' + contaDoCaso);
            if (contaDoCaso == null) {
                throw new MarcarReservaOmnibeesUseCaseException('Não foi possível encontrar uma conta associada ao caso');
            }

            conta = contaDoCaso;
        }

        Id idDaConta = conta.Id;     

        Administracao_Hotelaria__c hotel = obterHotel(entrada.obterCodigoDoHotel());

        Integer quantidadeDeDiarias = calcularQuantidadeDeDiarias(
            entrada.obterDataDeCheckIn(),
            entrada.obterDataDeCheckOut()
        );

        List<Asset> ativos = obterAtivos(
            quantidadeDeDiarias,
            conta
        );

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

        Resgate__c resgate = criarResgate(
            idDoCaso,
            idDaconta,
            saidaMarcarReservaOmnibeesFacade.obterNumeroDaReserva(),
            entradaMarcarReservaOmnibeesFacade.obterUniqueID()
        );

        resgateRepository.cadastrar(resgate);

        Item_de_Resgate__c itemDeResgate = criarItemDeResgate(
            resgate.Id,
            hotel.Id,
            entrada.obterDataDeCheckIn(),
            entrada.obterDataDeCheckOut()
        );

        resgateRepository.cadastrar(itemDeResgate);

        marcarAtivosComoReservados(resgate.Id, ativos);        

        ativoRepository.atualizar(ativos);

        List<Hospede__c> hospedes = criarHospedes(
            resgate.Id,
            hospedesNomeadosDosQuartos
        );

        hospedeRepository.inserir(hospedes);

        if (caso != null) {
            finalizarCaso(caso);

            casoRepository.atualizar(caso);
        }
    }

    private User obterUsuarioAtual () {
        Id idDoUsuarioAtual = System.UserInfo.getUserId();

        return usuarioRepository.obterUsuarioComConta(idDoUsuarioAtual);
    }

    private MarcarReservaOmnibeesFacade.MarcarReservaOmnibeesFacadeInput criarEntradaMarcarReservaOmnibeesFacade (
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

    private List<HospedesNomeadosOmnibees> criarHospedesNomeados (
        String nomeDoHospedePrincipal,
        List<HospedesOmnibees> hospedesDosQuartos
    ) {
        List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos = new List<HospedesNomeadosOmnibees>();

        Integer adultoAtual = 1;
        Integer criancaAtual = 1;

        for (Integer indiceHospedesDoQuarto = 0; indiceHospedesDoQuarto < hospedesDosQuartos.size(); indiceHospedesDoQuarto++) {
            HospedesOmnibees hospedesDoQuarto = hospedesDosQuartos[indiceHospedesDoQuarto];

            List<AdultoNomeadoOmnibees> adultosNomeados = new List<AdultoNomeadoOmnibees>();

            for (Integer indiceAdulto = 0; indiceAdulto < hospedesDoQuarto.getAdultos(); indiceAdulto++) {
                AdultoNomeadoOmnibees adultoNomeado = new AdultoNomeadoOmnibees();

                if (indiceHospedesDoQuarto == 0 && indiceAdulto == 0) {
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

            for (CriancaOmnibees crianca : hospedesDoQuarto.getCriancas()) {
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

    private Resgate__c criarResgate (
        Id idDoCaso,
        Id idDaConta,
        String numeroDaReserva,
        String uniqueID
    ) {        
        ResgateFactory.CriarResgateInput entradaCriarResgate = new ResgateFactory.CriarResgateInput();
        
        entradaCriarResgate.definirStatusComoConfirmado();
        entradaCriarResgate.definirTipoDeRegistroComoResgate();

        entradaCriarResgate.definirIdDoCaso(idDoCaso);
        entradaCriarResgate.definirIdDaConta(idDaConta);
        entradaCriarResgate.definirNumeroDaReserva(numeroDaReserva);
        entradaCriarResgate.definirUniqueID(uniqueID);

        return resgateFactory.criarResgate(entradaCriarResgate);
    }

    private Item_de_Resgate__c criarItemDeResgate (
        Id idDoResgate,
        Id idDoHotel,
        Date dataDoCheckIn,
        Date dataDoCheckOut
    ) {        
        ResgateFactory.CriarItemDeResgateInput entradaCriarItemDeResgate = new ResgateFactory.CriarItemDeResgateInput();
        
        entradaCriarItemDeResgate.definirItemComoHospedagem();
        entradaCriarItemDeResgate.definirTipoDeRegistroComoHotelReservaClubeMontreal();

        entradaCriarItemDeResgate.definirIdDoResgate(idDoResgate);
        entradaCriarItemDeResgate.definirIdDaAdministracaoHotelaria(idDoHotel);
        entradaCriarItemDeResgate.definirDataDeCheckIn(dataDoCheckIn);
        entradaCriarItemDeResgate.definirDataDeCheckOut(dataDoCheckOut);

        return resgateFactory.criarItemDeResgate(entradaCriarItemDeResgate);
    }

    private List<Hospede__c> criarHospedes (
        Id idDoResgate,
        List<HospedesNomeadosOmnibees> hospedesNomeadosDosQuartos
    ) {
        List<HospedeFactory.CriarHospedeInput> entradasCriarHospede = new List<HospedeFactory.CriarHospedeInput>();

        Integer quartoAtual = 1;

        for (HospedesNomeadosOmnibees hospedesNomeadosDoQuarto : hospedesNomeadosDosQuartos) {
            for (AdultoNomeadoOmnibees adultoNomeado : hospedesNomeadosDoQuarto.obterAdultos()) {
                HospedeFactory.CriarHospedeInput entradaCriarHospede = new HospedeFactory.CriarHospedeInput();

                entradaCriarHospede.definirTipoComoAdulto();
                entradaCriarHospede.definirQuarto(quartoAtual);
                entradaCriarHospede.definirIdDoResgate(idDoResgate);
                entradaCriarHospede.definirNomeDoHospede(adultoNomeado.obterNome());
                entradaCriarHospede.definirTipoRegistroReserva();
                entradasCriarHospede.add(entradaCriarHospede);
            }

            for (CriancaNomeadaOmnibees criancaNomeada : hospedesNomeadosDoQuarto.obterCriancas()) {
                HospedeFactory.CriarHospedeInput entradaCriarHospede = new HospedeFactory.CriarHospedeInput();

                entradaCriarHospede.definirTipoComoCrianca();
                entradaCriarHospede.definirQuarto(quartoAtual);
                entradaCriarHospede.definirIdDoResgate(idDoResgate);
                entradaCriarHospede.definirIdade(criancaNomeada.obterIdade());
                entradaCriarHospede.definirNomeDoHospede(criancaNomeada.obterNome());
                entradaCriarHospede.definirTipoRegistroReserva();
                entradasCriarHospede.add(entradaCriarHospede);
            }

            quartoAtual += 1;
        }

        List<Hospede__c> hospedes = new List<Hospede__c>();
        
        for (HospedeFactory.CriarHospedeInput entradaCriarHospede : entradasCriarHospede) {
            Hospede__c hospede = hospedeFactory.criarHospede(entradaCriarHospede);

            hospedes.add(hospede);
        }

        return hospedes;
    }

    private Administracao_Hotelaria__c obterHotel (Integer codigoDoHotel) {
        try {
            return administracaoHotelariaRepository.obterPorCodigoDoHotel(codigoDoHotel);
        } catch (QueryException ex) {
            throw new MarcarReservaOmnibeesUseCaseException('O hotel `' + codigoDoHotel + '` não pôde ser encontrado: ' + ex.getMessage(), ex);
        }
    }

    private Case obterCaso (Id idDoCaso) {
        Case caso = casoRepository.obterPorId(idDoCaso);

        if (caso == null) {
            throw new MarcarReservaOmnibeesUseCaseException('O caso `' + idDoCaso + '` não foi encontrado.');
        }

        return caso;
    }

    private List<Asset> obterAtivos (Integer quantidadeDeDiarias, Account conta) {
        List<Asset> ativos = ativoRepository.obterDisponiveisPorContaComLimite(conta.Id, quantidadeDeDiarias);

        Integer quantidadeDeAtivos = ativos.size();

        if (quantidadeDeDiarias != quantidadeDeAtivos) {
            throw new MarcarReservaOmnibeesUseCaseException('Deve existir pelo menos ' + quantidadeDeDiarias + ' ativo(s) para a conta `' + conta.Name + '`.');
        }

        return ativos;
    }

    public class Input {
        private Id idDoCaso;

        private Integer codigoDoHotel;

        private Date dataDeCheckIn;
        private Date dataDeCheckOut;

        private List<HospedesOmnibees> hospedesDosQuartos;
        private List<QuartoTarifadoOmnibees> quartosTarifados;

        public void definirIdDoCaso (Id idDoCaso) {
            this.idDoCaso = idDoCaso;
        }

        public void definirCodigoDoHotel (Integer codigoDoHotel) {
            this.codigoDoHotel = codigoDoHotel;
        }

        public void definirDataDeCheckIn (Date dataDeCheckIn) {
            this.dataDeCheckIn = dataDeCheckIn;
        }

        public void definirDataDeCheckOut (Date dataDeCheckOut) {
            this.dataDeCheckOut = dataDeCheckOut;
        }

        public void definirHospedesDosQuartos (List<HospedesOmnibees> hospedesDosQuartos) {
            this.hospedesDosQuartos = hospedesDosQuartos;
        }

        public void definirQuartosTarifados (List<QuartoTarifadoOmnibees> quartosTarifados) {
            this.quartosTarifados = quartosTarifados;
        }

        public Id obterIdDoCaso () {
            return idDoCaso;
        }

        public Integer obterCodigoDoHotel () {
            return codigoDoHotel;
        }       

        public Date obterDataDeCheckIn () {
            return dataDeCheckIn;
        }

        public Date obterDataDeCheckOut () {
            return dataDeCheckOut;
        }

        public List<HospedesOmnibees> obterHospedesDosQuartos () {
            return hospedesDosQuartos;
        }

        public List<QuartoTarifadoOmnibees> obterQuartosTarifados () {
            return quartosTarifados;
        }
    }

    public class MarcarReservaOmnibeesUseCaseException extends Exception {}
}