@isTest
public class AtualizarHospedesUseCaseTest {
    @TestSetup
    public static void criarDados() {
       criarUserCommunity();

       insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoEmpresaQuantidadeMaximaDeHoteisPorPagina();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ObterReservasDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetBookings';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';

        Request_Parameters__c request2 = DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoObterDisponibilidadeDeHoteisOmnibees();
        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.Name = 'AlterarReservaDeHotelOmnibees';
        request3.Endpoint__c = '/api/Pull/SendHotelResModify';
        request3.Content_Type__c = 'application/json';
        request3.Method__c = 'POST';
        request3.TimeOut__c = 120000;
        request3.Named_Credential__c = 'Omnibees';

        insert new List<Request_Parameters__c>{request, request2, request3};

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(false, direito);
        assunto.Id_Externo__c = IdExternoDeAdministracaodeAssuntos.ADICIONAR_OU_ALTERAR_HOSPEDES;
        insert assunto;

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Resgate__c reserva = TestUtils.criarReserva(false, conta, caso, admHotelariaHotel);
        reserva.Numero_da_reserva__c = 'RES037987-1749';
        reserva.Check_In__c = Date.newInstance(2023, 04, 04);
        reserva.Check_out__c = Date.newInstance(2023, 04, 06);
        reserva.Data_Cancelamento_Gratis__c = Date.newInstance(2023, 04, 03);

        insert reserva;

        List<Item_de_resgate__c> listaItemResgate = new List<Item_de_resgate__c>();
        Item_de_resgate__c quarto = TestUtils.criarQuartoDaReserva(false, reserva);
        quarto.RoomId__c = 5631;
        listaItemResgate.add(quarto);

        Item_de_resgate__c quarto2 = TestUtils.criarQuartoDaReserva(false, reserva);
        quarto2.RoomId__c = 5629;
        listaItemResgate.add(quarto2);

        insert listaItemResgate;

        List<Hospede__c> hospedes = new List<Hospede__c>();
        Hospede__c hospede = TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Joãozinho Souza', HospedePickListsValues.ADULTO, null);
        hospedes.add(hospede);
        Hospede__c hospede2 = TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Mariazinha Souza', HospedePickListsValues.ADULTO, null);
        hospedes.add(hospede2);
        Hospede__c hospede3 = TestUtils.criarHospedeDaReserva(false, reserva, quarto2, 'Pedrinho Souza', HospedePickListsValues.ADULTO, null);
        hospedes.add(hospede3);
        Hospede__c hospede4 = TestUtils.criarHospedeDaReserva(false, reserva, quarto2, 'Vasquinho Souza', HospedePickListsValues.CRIANCA, 4);
        hospedes.add(hospede4);
        insert hospedes;
    }

    static AtualizarHospedesUseCase.Entrada configurarEntrada() {
        AtualizarHospedesUseCase.Entrada entrada = new AtualizarHospedesUseCase.Entrada();

        HospedesOmnibees quarto = new HospedesOmnibees();
        quarto.definirAdultos(2);
        quarto.definirCriancas(new List<CriancaOmnibees>());

        CriancaOmnibees crianca = new CriancaOmnibees();
        crianca.definirIdade(4);

        HospedesOmnibees quarto2 = new HospedesOmnibees();
        quarto.definirAdultos(1);
        quarto.definirCriancas(new List<CriancaOmnibees>{crianca});

        AdultoNomeadoOmnibees adulto = new AdultoNomeadoOmnibees();
        adulto.definirPrincipal(true);
        adulto.definirNome('Joãozinho Souza');

        AdultoNomeadoOmnibees adulto2 = new AdultoNomeadoOmnibees();
        adulto2.definirPrincipal(false);
        adulto2.definirNome('Mariazinha Souza');

        AdultoNomeadoOmnibees adulto3 = new AdultoNomeadoOmnibees();
        adulto3.definirPrincipal(false);
        adulto3.definirNome('Pedrinho Souza');

        CriancaNomeadaOmnibees criancaNomeada = new CriancaNomeadaOmnibees();
        criancaNomeada.definirIdade(4);
        criancaNomeada.definirNome('Vasquinho Souza');

        HospedesNomeadosOmnibees hospedeNomeado = new HospedesNomeadosOmnibees();
        hospedeNomeado.definirAdultos(new List<AdultoNomeadoOmnibees>{adulto, adulto2, adulto3});
        hospedeNomeado.definirCriancas(new List<CriancaNomeadaOmnibees>{criancaNomeada});

        entrada.codigoDoHotel = 1749;
        entrada.dataDeCheckIn = Date.newInstance(2023, 04, 04);
        entrada.dataDeCheckOut = Date.newInstance(2023, 04, 06);
        entrada.numeroDaReserva = 'RES037987-1749';
        entrada.numeroDoQuarto = '2';
        entrada.hospedesNomeados = new List<HospedesNomeadosOmnibees>{hospedeNomeado};
        entrada.hospedesDosQuartos = new List<HospedesOmnibees>{quarto, quarto2};
        entrada.nomesAlterados = new Map<String, String> {
            'Joãozinho Souza' => 'Joãozinho Souza alterado',
            'Mariazinha Souza' => 'Mariazinha Souza alterado',
            'Pedrinho Souza' => 'Pedrinho Souza alterado',
            'Vasquinho Souza' => 'Vasquinho Souza alterado'
        };
        return entrada;
    }

    static MultiHttpCalloutMock multiStaticMockResource() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
        multiStaticMock.validarOrdemChamada();
        Integer ordem = 1;

        StaticResourceCalloutMock mockObterReserva = new StaticResourceCalloutMock();
        mockObterReserva.setStaticResource('PostObterReservaParaAlteracaoDeHospedeOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetBookings{'+ordem+'}', mockObterReserva);

        ordem = 2;
        StaticResourceCalloutMock mockDispHotel = new StaticResourceCalloutMock();
        mockDispHotel.setStaticResource('ObterDisponibilidadeDeHoteisParaAlteracaoResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetHotelAvail{'+ordem+'}', mockDispHotel);

        ordem = 3;
        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarHospedesOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify{'+ordem+'}', mockAlterarReserva);

        ordem = 4;
        StaticResourceCalloutMock mockAlterarReservaCommit = new StaticResourceCalloutMock();
        mockAlterarReservaCommit.setStaticResource('PostAlterarReservaOmnibeesCommit');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify{'+ordem+'}', mockAlterarReservaCommit);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        return multiStaticMock;
    }

    @isTest
    static void deveAlterarNomeDosHospedesPelaComunidadeTest() {
        multiStaticMockResource();
        AtualizarHospedesUseCase.Entrada entrada = configurarEntrada();
<<<<<<< HEAD
        entrada.dataCancelamentoGratis = Date.today();
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        entrada.idResgate = resgate.Id;
        entrada.isCommunity = true;
        entrada.alterarDatas = false;

        User u = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];

        Test.startTest();
        System.runAs(u){
            new AtualizarHospedesUseCase(entrada).atualizar();
        }
        Test.stopTest();

        List<String> nomes = new List<String> {
            'Joãozinho Souza alterado',
            'Mariazinha Souza alterado',
            'Pedrinho Souza alterado',
            'Vasquinho Souza alterado'
        };
        List<Hospede__c> hospedes = [SELECT Id FROM Hospede__c WHERE Name Like :nomes AND Resgate__c =: resgate.Id];
        System.assertEquals(4, hospedes.size());
        List<Case> casos = [SELECT Id FROM Case];
        System.assertEquals(2, casos.size());
    }

    @isTest
    static void deveAlterarNomeDosHospedesPeloConsoleDeAtendimentoTest() {
        multiStaticMockResource();
        AtualizarHospedesUseCase.Entrada entrada = configurarEntrada();
<<<<<<< HEAD
        entrada.dataCancelamentoGratis = Date.newInstance(2023, 04, 04);

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        entrada.idResgate = resgate.Id;
        entrada.isCommunity = false;
        entrada.alterarDatas = false;

        Test.startTest();
        new AtualizarHospedesUseCase(entrada).atualizar();
        Test.stopTest();

        List<String> nomes = new List<String> {
            'Joãozinho Souza alterado',
            'Mariazinha Souza alterado',
            'Pedrinho Souza alterado',
            'Vasquinho Souza alterado'
        };
        List<Hospede__c> hospedes = [SELECT Id FROM Hospede__c WHERE Name Like :nomes AND Resgate__c =: resgate.Id];
        System.assertEquals(4, hospedes.size());
        List<Case> casos = [SELECT Id FROM Case];
        System.assertEquals(2, casos.size());
    }

    private static void criarUserCommunity() {
        User UserWithRole = [SELECT id, Name, UserRole.Name FROM User WHERE UserRole.PortalType = 'None' AND Profile.Name = 'Administrador do Sistema' AND isActive = true LIMIT 1];
        User u;
        Account acc;
        System.runAs(UserWithRole){
            acc = TestUtils.criarConta(false);
            acc.Numero_do_Documento_1__c = '39137050826';
            acc.Email__c = 'contatesteatualizarhospedes@gmail.com';
            insert acc;
            Contact c = TestUtils.criarContato(acc, false);
            c.Email = 'contatotesteatualizarhospedes@gmail.com';
            insert c;

            u = new User(
                FirstName = 'TestFN2',
                LastName = 'TestLN2',
                Email = 'testsf2@invalid.com',
                ProfileId = [SELECT id FROM Profile WHERE UserLicense.Name LIKE '%Community%' LIMIT 1].Id,
                Username = 'testsf2vjkf2@invalidtest.com',
                Title = 'TestTitle',
                Alias = 'TeA2',
                TimeZoneSidKey = 'America/Sao_Paulo',
                LanguageLocaleKey = 'pt_BR',
                LocaleSidKey = 'pt_BR',
                EmailEncodingKey = 'UTF-8',
                ContactId = c.Id,
                isActive = true
            );
            insert u;
        }
    }
}