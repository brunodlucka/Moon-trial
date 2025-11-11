@IsTest
public class MarcarReservaOmnibeesUseCaseTest {

    @TestSetup
    static void criarDados(){
        Empresa__c configuracao = new Empresa__c();
        configuracao.Name = 'QtdMaximaDeHoteisPorPagina';
        configuracao.Valor__c = '50';
        insert configuracao;
    }
    
    public static Account criarConta () {
        Account conta = TestUtils.criarConta(false);
        conta.Name = 'John Doe';
        conta.Celular__c = '11981943816';
        return conta;
    }

    public static Case criarCaso (Id idDaConta) {
        return new Case(
            AccountId = idDaConta
        );
    }

    public static Administracao_Hotelaria__c criarCidade () {
        return new Administracao_Hotelaria__c(
            Cidade_Omnibees__c = 'Cidade 1',
            Estado_Omnibees__c = 'Estado 1',
            Pais_Omnibees__c = 'Pais 1',
            Id_da_cidade_Omnibees__c = '1',
            Id_do_estado_Omnibees__c = '1',
            Id_do_pais_Omnibees__c = '1',
            RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES
        );
    }

    public static Administracao_Hotelaria__c criarHotel (Id idDaCidade) {
        return new Administracao_Hotelaria__c(
            Id_do_hotel_Omnibees__c = '1054',
            Hotel_Omnibees__c = 'Hotel 1054',
            Localizacao__c = idDaCidade,
            RecordTypeId = AdministracaoHotelariaTipoDeRegistro.HOTEIS
        );
    }

    private static List<Asset> criarAtivosDisponiveis (Id idDaConta, Integer quantidadeDeAtivos, Id idDaAssinatura, Product2 produto) {
        List<Asset> ativos = new List<Asset>();

        for (Integer indice = 0; indice < quantidadeDeAtivos; indice++) {
            Asset ativo = new Asset(
                AccountId = idDaConta,
                Status = 'Disponível',
                Name = 'Diária disponível ' + indice,
                SBQQ__CurrentSubscription__c = idDaAssinatura,
                Data_Validade_Fim__c = Date.Today().addDays(5),
                Product2Id = produto.Id
            );

            ativos.add(ativo);
        }

        return ativos;
    }

    private static SBQQ__Subscription__c criarAssinatura(id idDaConta) {
        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = idDaConta;
        // assinatura.SBQQ__Contract__c = contrato.Id;
        // assinatura.SBQQ__Product__c = produto.Id;
        assinatura.SBQQ__Quantity__c = 7;
        assinatura.Status__c = 'Ativo';
        assinatura.SBQQ__ListPrice__c = 200;
        assinatura.SBQQ__NetPrice__c = 200;

        return assinatura;
    }

    private static void configurarCenarioValido () {
        Account conta = criarConta();
        insert conta;

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Minimo__c = 0;
        produto.Valor_Maximo__c = 9999;
        insert produto;        

        Case caso = criarCaso(conta.Id);
        insert caso;

        SBQQ__Subscription__c assinatura = criarAssinatura(conta.Id);
        insert assinatura;

        List<Asset> ativos = criarAtivosDisponiveis(conta.Id, 7, assinatura.Id, produto);
        insert ativos;

        Administracao_Hotelaria__c cidade = criarCidade();
        insert cidade;

        Administracao_Hotelaria__c hotel = criarHotel(cidade.Id);
        insert hotel;

        insert MarcarReservaOmnibeesCalloutFixtures.criarConfiguracaoDeObterReservaOmnibees();
        insert MarcarReservaOmnibeesCalloutFixtures.criarConfiguracaoCriarReservaDeHotelOmnibees();
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoObterDisponibilidadeDeHoteisOmnibees();

        Test.setMock(HttpCalloutMock.class, MarcarReservaOmnibeesFacadeFixtures.criarMockDeSucesso());
    }

    private static void configurarCenarioSemConta () {
        Case caso = criarCaso(null);

        insert caso;

        Administracao_Hotelaria__c cidade = criarCidade();

        insert cidade;

        Administracao_Hotelaria__c hotel = criarHotel(cidade.Id);

        insert hotel;
    }

    private static void configurarCenarioSemCaso () {
        Account conta = criarConta();
        insert conta;

        SBQQ__Subscription__c assinatura = criarAssinatura(conta.Id);
        insert assinatura;

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Minimo__c = 0;
        produto.Valor_Maximo__c = 9999;
        insert produto;   

        List<Asset> ativos = criarAtivosDisponiveis(conta.Id, 7, assinatura.Id, produto);
        insert ativos;

        Administracao_Hotelaria__c cidade = criarCidade();
        insert cidade;

        Administracao_Hotelaria__c hotel = criarHotel(cidade.Id);
        insert hotel;
    }

    private static void configurarCenarioSemAtivos () {
        Account conta = criarConta();
        insert conta;

        Case caso = criarCaso(conta.Id);
        insert caso;

        Administracao_Hotelaria__c cidade = criarCidade();
        insert cidade;

        Administracao_Hotelaria__c hotel = criarHotel(cidade.Id);
        insert hotel;
    }

    public static HospedesNomeadosOmnibees criarHospedesDoQuartoComDoisAdultosDuasCriancas () {
        HospedesNomeadosOmnibees hospedesNomeados = new HospedesNomeadosOmnibees();
        hospedesNomeados.adultos = new List<AdultoNomeadoOmnibees>();
        hospedesNomeados.criancas = new List<CriancaNomeadaOmnibees>();

        AdultoNomeadoOmnibees adulto1 = new AdultoNomeadoOmnibees();
        adulto1.definirPrincipal(true);
        adulto1.definirNome('Kratos');
        adulto1.definirDataNascimento(Date.today().addYears(-18));
        adulto1.definirCpf('45847961901');
        hospedesNomeados.adultos.add(adulto1);

        AdultoNomeadoOmnibees adulto2 = new AdultoNomeadoOmnibees();
        adulto2.definirPrincipal(false);
        adulto2.definirNome('Rubinho');    
        hospedesNomeados.adultos.add(adulto2);

        CriancaNomeadaOmnibees crianca1 = new CriancaNomeadaOmnibees();
        crianca1.definirNome('Atreus');
        crianca1.definirIdade(8);
        crianca1.definirDataNascimento(Date.today().addYears(-10));
        crianca1.definirCpf('45847961901');
        hospedesNomeados.criancas.add(crianca1);

        CriancaNomeadaOmnibees crianca2 = new CriancaNomeadaOmnibees();
        crianca2.definirNome('Dudu');
        crianca2.definirIdade(12);
        hospedesNomeados.criancas.add(crianca2);

        return hospedesNomeados;
    }

    public static QuartoTarifadoOmnibees criarQuartoTarifado () {
        QuartoTarifadoOmnibees quartoTarifado = new QuartoTarifadoOmnibees();

        quartoTarifado.definirIdDaTarifa(34613);
        quartoTarifado.definirIdDoQuarto(26997);
        quartoTarifado.definirPolitica('Cancelado');
        quartoTarifado.definirPolitica('Cancelado');        
        quartoTarifado.definirQuantidadeDeAdultos(2);
        quartoTarifado.definirQuantidadeDeCriancas(2);
        quartoTarifado.definirAmountIncludingMarkup(true);
        quartoTarifado.definirAmountIsPackage(false);
        quartoTarifado.definirQuantidadeDeAdultos(2);
        quartoTarifado.definirQuantidadeDeCriancas(2);
		quartoTarifado.definirRoomStayCandidateRPH(0);
        quartoTarifado.definirTotalAfterTax(1969.28);

        return quartoTarifado;
    }

    private static MarcarReservaOmnibeesUseCase.Input criarMarcarReservaOmnibeesUseCaseInput (
        Id idDoCaso,
        Id idDaConta
    ) {
        MarcarReservaOmnibeesUseCase.Input entrada = new MarcarReservaOmnibeesUseCase.Input();
        
        entrada.definirIdDoCaso(idDoCaso);
        entrada.definirCodigoDoHotel(1054);
        entrada.definirDataDeCheckIn(Date.today().addDays(5));
        entrada.definirDataDeCheckOut(Date.today().addDays(12));

        entrada.definirHospedesDosQuartos(new List<HospedesNomeadosOmnibees> {
            criarHospedesDoQuartoComDoisAdultosDuasCriancas()
        });

        entrada.definirQuartosTarifados(new List<QuartoTarifadoOmnibees> {
            criarQuartoTarifado()
        });

        entrada.definirMapaAssinaturasAtivas(montarMapaDeAssinaturasAtivas()); //Gabriel

        return entrada;
    }

    private static Map<Id, SubscriptionOmnibees> montarMapaDeAssinaturasAtivas() {
        SBQQ__Subscription__c assinatura = obterAssinatura();
        Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas = new Map<Id,SubscriptionOmnibees>();

        SubscriptionOmnibees subOmnibees = new SubscriptionOmnibees();
        subOmnibees.diariasDisponiveis = Integer.valueOf(assinatura.SBQQ__Quantity__c);
        subOmnibees.diariasSelecionadas = Integer.valueOf(assinatura.SBQQ__Quantity__c);
        subOmnibees.idDaAssinatura = assinatura.Id;
        subOmnibees.nomeAssinatura = assinatura.Name;

        if(subOmnibees.diariasSelecionadas > 0) {
            mapAssinaturasAtivas.put(subOmnibees.idDaAssinatura, subOmnibees);
        }

        return mapAssinaturasAtivas;
    }

    private static MarcarReservaOmnibeesUseCase criarMarcarReservaOmnibeesUseCase () {
        MarcarReservaOmnibeesUseCase marcarReservaOmnibeesUseCase = new MarcarReservaOmnibeesUseCase();

        marcarReservaOmnibeesUseCase.definirHorarioDeCheckIn('02:00 PM');
        marcarReservaOmnibeesUseCase.definirHorarioDeCheckOut('01:00 PM');
        marcarReservaOmnibeesUseCase.definirDataDeCheckIn(Date.today().addDays(5));
        marcarReservaOmnibeesUseCase.definirDataDeCheckOut(Date.today().addDays(12));

        marcarReservaOmnibeesUseCase.definirHospedeFactory(new HospedeFactory());
        marcarReservaOmnibeesUseCase.definirResgateFactory(new ResgateFactory());
        marcarReservaOmnibeesUseCase.definirUsuarioRepository(new UserRepository());
        marcarReservaOmnibeesUseCase.definirCasoRepository(new CaseRepository());
        MarcarReservaOmnibeesUseCase.definirAtivoRepository(new AssetRepository());
        marcarReservaOmnibeesUseCase.definirResgateRepository(new ResgateRepository());
        marcarReservaOmnibeesUseCase.definirHospedeRepository(new HospedeRepository());
        marcarReservaOmnibeesUseCase.definirAdministracaoHotelariaRepository(new AdministracaoHotelariaRepository());
        marcarReservaOmnibeesUseCase.definirMarcarReservaOmnibeesFacade(new MarcarReservaOmnibeesFacade(
            new MarcarReservaOmnibeesCallout(),
            new DisponibilidadeHoteisOmnibeesCallout()
        ));

        return marcarReservaOmnibeesUseCase;
    }

    private static void executarMarcacaoDeReserva (
        Id idDoCaso, Id idDaConta
    ) {
        MarcarReservaOmnibeesUseCase marcarReservaOmnibeesUseCase = criarMarcarReservaOmnibeesUseCase();

        marcarReservaOmnibeesUseCase.executar(
            criarMarcarReservaOmnibeesUseCaseInput(idDoCaso, idDaConta)
        );
    }

    /* Método foi excluido da classe - 30/08/2022
    @IsTest
    public static void deveCalcularQuantidadeDeDiarias () {
        Date dataDeCheckIn = Date.today().addDays(8);
        Date dataDeCheckOut = Date.today().addDays(21);

        Integer quantidadeDeDiarias = MarcarReservaOmnibeesUseCase.calcularQuantidadeDeDiarias(dataDeCheckIn, dataDeCheckOut);

        System.assertEquals(13, quantidadeDeDiarias);
    }*/

    @IsTest
    public static void deveCriarResgateComDadosValidos () {
        configurarCenarioValido();

        Case caso = obterCaso();
        System.debug('Caso account  1 -->' + caso.AccountId);
        Account conta = obterConta();

        Test.startTest();

        executarMarcacaoDeReserva(caso.Id, conta.Id);

        Test.stopTest();

        Resgate__c resgate = obterResgate();

        System.assertEquals(caso.Id, resgate.Caso__c);
        System.assertEquals(conta.Id, resgate.Conta__c);
        System.assertEquals('RES040664-1054', resgate.Numero_da_Reserva__c);
        System.assertEquals('Confirmado', resgate.Status__c);
        System.assertEquals('Reserva_Clube_Montreal', resgate.RecordType.DeveloperName);
    }

    @IsTest
    public static void deveCriarItemDeResgateComDadosValidos () {
        configurarCenarioValido();

        Case caso = obterCaso();
        Account conta = obterConta();

        Test.startTest();

        executarMarcacaoDeReserva(caso.Id, conta.Id);

        Test.stopTest();

        Resgate__c resgate = obterResgate();
        Administracao_Hotelaria__c hotel = obterHotel();
        Item_de_Resgate__c itemDeResgate = obterItemDeResgate();

        Date dataDeCheckInDaReservaEsperada = Date.today().addDays(5);
        Date dataDeCheckOutDaReservaEsperada = Date.today().addDays(12);

        System.assertEquals('Hospedagem', itemDeResgate.Item__c);
        System.assertEquals('Hotel_Reserva_Clube_Montreal', itemDeResgate.RecordType.DeveloperName);

        System.assertEquals(resgate.Id, itemDeResgate.Resgate__c);
        // System.assertEquals(hotel.id, itemDeResgate.Administracao_Hotelaria__c); //comentado temporariamente - Gabriel
        // System.assertEquals(dataDeCheckInDaReservaEsperada, itemDeResgate.Check_in__c); //comentado temporariamente - Gabriel
        // System.assertEquals(dataDeCheckOutDaReservaEsperada, itemDeResgate.Check_out__c); //comentado temporariamente - Gabriel
    }

    @IsTest
    public static void deveAtualizarAtivosComDadosValidos () {
        configurarCenarioValido();

        Case caso = obterCaso();
        Account conta = obterConta();
        List<Asset> ativosAntes = obterAtivos();
        System.debug('GABRIEL >>>>>>> ATIVOS NA CLASSE DE TESTE ANTES DA MARCACAO >>>>>> ' + ativosAntes);

        Test.startTest();

        executarMarcacaoDeReserva(caso.Id, conta.Id);

        Test.stopTest();

        List<Asset> ativos = obterAtivos();
        System.debug('GABRIEL >>>>>>> ATIVOS NA CLASSE DE TESTE APOS A MARCACAO >>>>>> ' + ativos);
        
        Resgate__c resgate = obterResgate();

        Date dataDeCheckIn = Date.today().addDays(5);
        Date dataDeCheckOut = Date.today().addDays(12);

        

        Integer quantidadeDeDiarias = dataDeCheckIn.daysBetween(dataDeCheckOut);

        System.assertEquals(quantidadeDeDiarias, ativos.size());
        System.debug('QUANTIDADE DE DIARIAS: '+ativos.size());

        

        for (Asset ativo : ativos) {
           
            System.assertEquals('Reservado', ativo.Status);
            System.assertEquals(resgate.Id, ativo.Resgate__c);
            System.assertEquals(Date.today(), ativo.Data_de_Utilizacao__c);
        } 
    }
    
    @IsTest
    public static void deveCriarHospedesComDadosValidos () {
        configurarCenarioValido();

        Case caso = obterCaso();
        Account conta = obterConta();

        Test.startTest();

        executarMarcacaoDeReserva(caso.Id, conta.Id);

        Test.stopTest();

        Resgate__c resgate = obterResgate();
        List<Hospede__c> hospedes = obterHospedes();

        System.assertEquals(4, hospedes.size());

        System.assertEquals(1, hospedes[0].Quarto__c);
        System.assertEquals('Kratos', hospedes[0].Name);
        System.assertEquals('Adulto', hospedes[0].Tipo__c);

        System.assertEquals(1, hospedes[1].Quarto__c);
        System.assertEquals('Rubinho', hospedes[1].Name);
        System.assertEquals('Adulto', hospedes[1].Tipo__c);

        System.assertEquals(1, hospedes[2].Quarto__c);
        System.assertEquals(8, hospedes[2].Idade__c);
        System.assertEquals('Atreus', hospedes[2].Name);
        System.assertEquals('Criança', hospedes[2].Tipo__c);

        System.assertEquals(1, hospedes[3].Quarto__c);
        System.assertEquals(12, hospedes[3].Idade__c);
        System.assertEquals('Dudu', hospedes[3].Name);
        System.assertEquals('Criança', hospedes[3].Tipo__c);
    }

    @IsTest
    public static void deveFinalizarCaso () {
        configurarCenarioValido();

        Case caso = obterCaso();
        Account conta = obterConta();

        Test.startTest();

        executarMarcacaoDeReserva(caso.Id, conta.Id);

        Test.stopTest();

        Case casoAtualizado = obterCaso();

        System.assertEquals('Finalizado', casoAtualizado.Status);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoCasoNaoForEncontrado () {
        configurarCenarioSemCaso();

        Id idDoCasoInexistente = '50004000008smCfAAI';
        Account conta = obterConta();

        Exception excecaoLancada;

        Test.startTest();

        try {
            executarMarcacaoDeReserva(idDoCasoInexistente, conta.Id);
        } catch (Exception ex) {
            excecaoLancada = ex;
        }

        Test.stopTest();

        garantirQueExcecaoFoiLancada(excecaoLancada);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoIdDaContaForNulo () {
        configurarCenarioSemConta();

        Case caso = obterCaso();

        Exception excecaoLancada;

        Test.startTest();

        try {
            executarMarcacaoDeReserva(caso.Id, null);
        } catch (Exception ex) {
            excecaoLancada = ex;
        }

        Test.stopTest();

        garantirQueExcecaoFoiLancada(excecaoLancada);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoContaNaoForEncontrada () {
        configurarCenarioSemConta();

        Case caso = obterCaso();
        Id idDeContaInexistente = '00104000016ty47AAA';

        Exception excecaoLancada;

        Test.startTest();

        try {
            executarMarcacaoDeReserva(caso.Id, idDeContaInexistente);
        } catch (Exception ex) {
            excecaoLancada = ex;
        }

        Test.stopTest();

        garantirQueExcecaoFoiLancada(excecaoLancada);
    }

    @IsTest
    public static void deveLancarExcecaoQuandoNaoHouverAtivos () {
        configurarCenarioSemAtivos();

        Case caso = obterCaso();
        Account conta = obterConta();

        Exception excecaoLancada;

        Test.startTest();

        try {
            executarMarcacaoDeReserva(caso.Id, conta.Id);
        } catch (Exception ex) {
            excecaoLancada = ex;
        }

        Test.stopTest();

        garantirQueExcecaoFoiLancada(excecaoLancada);
    }

    private static Case obterCaso () {
        return [SELECT Id, AccountId, Status FROM Case];
    }

    private static Account obterConta () {
        return [SELECT Id, Name FROM Account];
    }
    
    private static List<Hospede__c> obterHospedes () {
        return [SELECT Id, Name, Tipo__c, Quarto__c, Idade__c, Resgate__c FROM Hospede__c];
    }

    private static Resgate__c obterResgate () {
        return [SELECT Id, Caso__c, Conta__c, Status__c, Numero_da_Reserva__c, RecordType.DeveloperName FROM Resgate__c];
    }

    private static SBQQ__Subscription__c obterAssinatura() {
        return [SELECT Id, Name, SBQQ__Quantity__c, Status__c FROM SBQQ__Subscription__c];
    }

    private static Item_de_Resgate__c obterItemDeResgate () {
        return [
            SELECT Id,
                Item__c,
                Valor__c, 
                Check_in__c, 
                Check_out__c, 
                Resgate__c,
                Administracao_Hotelaria__c, 
                RecordType.DeveloperName 
            FROM Item_de_Resgate__c
        ];
    }

    private static List<Asset> obterAtivos () {
        return [SELECT Id, Status, Resgate__c, Data_de_Utilizacao__c, Data_Validade_Fim__c, SBQQ__CurrentSubscription__c FROM Asset];
    }

    private static Administracao_Hotelaria__c obterHotel () {
        return [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordTypeId = :AdministracaoHotelariaTipoDeRegistro.HOTEIS];
    }

    private static void garantirQueExcecaoFoiLancada (Exception excecao) {
        System.assertNotEquals(null, excecao, 'Deveria lançar exceção');
    }
}