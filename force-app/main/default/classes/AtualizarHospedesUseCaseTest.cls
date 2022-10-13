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

        Resgate__c reserva = TestUtils.criarReserva(true, conta, caso, admHotelariaHotel);

        List<Item_de_resgate__c> listaItemResgate = new List<Item_de_resgate__c>();
        Item_de_resgate__c quarto = TestUtils.criarQuartoDaReserva(false, reserva);
        quarto.RoomId__c = 2892;
        listaItemResgate.add(quarto);

        insert listaItemResgate;
        
        List<Hospede__c> hospedes = new List<Hospede__c>();
        Hospede__c hospede = TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Hospede1', HospedePickListsValues.ADULTO, null);
        hospedes.add(hospede);
        Hospede__c hospede2 = TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Hospede2', HospedePickListsValues.ADULTO, null);
        hospedes.add(hospede2);
        Hospede__c hospede3 = TestUtils.criarHospedeDaReserva(false, reserva, quarto, 'Hospede3', HospedePickListsValues.CRIANCA, 3);
        hospedes.add(hospede3);
        insert hospedes;
    }

    static AlterarReservaOmnibeesUseCase.Entrada configurarEntrada() {
        AlterarReservaOmnibeesUseCase.Entrada entrada = new AlterarReservaOmnibeesUseCase.Entrada();

        HospedesOmnibees hospede = new HospedesOmnibees();
        hospede.definirAdultos(2);
        hospede.definirCriancas(new List<CriancaOmnibees>());

        AdultoNomeadoOmnibees adulto = new AdultoNomeadoOmnibees();
        adulto.definirPrincipal(true);
        adulto.definirNome('Adulto1');

        AdultoNomeadoOmnibees adulto2 = new AdultoNomeadoOmnibees();
        adulto2.definirPrincipal(false);
        adulto2.definirNome('Adulto2');

        CriancaNomeadaOmnibees crianca = new CriancaNomeadaOmnibees();
        crianca.definirIdade(3);
        crianca.definirNome('Crianca1');   

        HospedesNomeadosOmnibees hospedeNomeado = new HospedesNomeadosOmnibees();
        hospedeNomeado.definirAdultos(new List<AdultoNomeadoOmnibees>{adulto, adulto2});
        hospedeNomeado.definirCriancas(new List<CriancaNomeadaOmnibees>{crianca});

        entrada.codigoDoHotel = 1053;
        entrada.dataDeCheckIn = Date.today().addDays(7);
        entrada.dataDeCheckOut = Date.today().addDays(12);
        entrada.numeroDaReserva = 'RES051263-1053';
        entrada.numeroDoQuarto = '1';
        entrada.hospedesNomeados = new List<HospedesNomeadosOmnibees>{hospedeNomeado};
        entrada.hospedesDosQuartos = new List<HospedesOmnibees>{hospede};
		entrada.hospedeAEntrarDaReserva = new Map<String, String>{'Hospede1'=>'Adulto1', 'Hospede2'=>'Adulto2', 'Hospede3'=>'Crianca1'};
        entrada.hospedeASairDaReserva = new List<String>{'Hospede1', 'Hospede2', 'Hospede3'};
        return entrada;
    }

    static MultiHttpCalloutMock multiStaticMockResource() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();
		multiStaticMock.validarOrdemChamada();
        Integer ordem = 1;
        
        StaticResourceCalloutMock mockObterReserva = new StaticResourceCalloutMock();
        mockObterReserva.setStaticResource('PostObterReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetBookings{'+ordem+'}', mockObterReserva);
        
        ordem = 2;
        StaticResourceCalloutMock mockDispHotel = new StaticResourceCalloutMock();
        mockDispHotel.setStaticResource('GetHotelAvailResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetHotelAvail{'+ordem+'}', mockDispHotel);

        ordem = 3;
        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify{'+ordem+'}', mockAlterarReserva);
        
        ordem = 4;
        StaticResourceCalloutMock mockAlterarReservaCommit = new StaticResourceCalloutMock();
        mockAlterarReservaCommit.setStaticResource('PostAlterarReservaOmnibeesCommit');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify{'+ordem+'}', mockAlterarReservaCommit);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        return multiStaticMock;
    }
    
    @isTest
    static void deveAlterarNomeDosHospedesTest() {
        multiStaticMockResource();
        AlterarReservaOmnibeesUseCase.Entrada entrada = configurarEntrada();
        Resgate__c resgate = TestUtils.obterPrimeiraReservaEncontrada();
        User u = [SELECT id, AccountId FROM User WHERE Username = 'testsf2vjkf2@invalidtest.com'];
        Test.startTest();
        System.runAs(u){
        	new AtualizarHospedesUseCase().atualizar(entrada, resgate.Id, true);        
        }
        Test.stopTest();
        List<String> nomes = new List<String>{'Adulto1','Adulto2','Crianca1'};
        List<Hospede__c> hospedes = [SELECT Id FROM Hospede__c WHERE Name Like :nomes AND Resgate__c =: resgate.Id];
        System.assertEquals(3, hospedes.size());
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