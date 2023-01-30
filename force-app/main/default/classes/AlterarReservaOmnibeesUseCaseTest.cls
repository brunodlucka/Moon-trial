/**
 * @Author: Daniel Fehnle
 * @Descrição: Classe de teste referente a AlterarReservaOmnibeesUseCase
 * @Data: 13/09/2022
 */
@isTest
public class AlterarReservaOmnibeesUseCaseTest 
{
    @TestSetup
    public static void criarDados() 
    {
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

        Request_Parameters__c request4 = PesquisarHoteisCalloutOmnibeesFixtures.criarConfiguracaoPesquisarHoteisOmnibees();

        insert new List<Request_Parameters__c>{request, request2, request3, request4};
        insert DispHoteisOmnibeesCalloutFixtures.criarConfiguracaoEmpresaQuantidadeMaximaDeHoteisPorPagina();
    }

    static AlterarReservaOmnibeesUseCase.Entrada configurarEntrada()
    {
        AlterarReservaOmnibeesUseCase.Entrada entrada = new AlterarReservaOmnibeesUseCase.Entrada();

        HospedesOmnibees hospede = new HospedesOmnibees();
        hospede.definirAdultos(2);
        hospede.definirCriancas(new List<CriancaOmnibees>());

        AdultoNomeadoOmnibees adulto = new AdultoNomeadoOmnibees();
        adulto.definirPrincipal(true);
        adulto.definirNome('Teste Principal');

        AdultoNomeadoOmnibees adulto2 = new AdultoNomeadoOmnibees();
        adulto2.definirPrincipal(false);
        adulto2.definirNome('Teste Não Principal');

        CriancaNomeadaOmnibees crianca = new CriancaNomeadaOmnibees();
        crianca.definirIdade(3);
        crianca.definirNome('Teste Criança');   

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

        return entrada;
    }

    static List<OmnibeesData.RoomRate> montarNovosRoomRates(AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse) {
        List<OmnibeesData.RoomRate> novosRoomRates = new List<OmnibeesData.RoomRate>();

        for(OmnibeesData.RoomRate roomRate : obterReservaResponse.obterRoomStays().get(0).obterRoomRates()) {
            roomRate.EffectiveDate = Datetime.now().addDays(7);
            roomRate.ExpireDate = Datetime.now().addDays(12);
            novosRoomRates.add(roomRate);
        }

        return novosRoomRates;
    }

    static MultiHttpCalloutMock multiStaticMockResource()
    {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockObterReserva = new StaticResourceCalloutMock();
        mockObterReserva.setStaticResource('PostObterReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetBookings', mockObterReserva);

        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);

        StaticResourceCalloutMock mockDispHotel = new StaticResourceCalloutMock();
        mockDispHotel.setStaticResource('GetHotelAvailResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetHotelAvail', mockDispHotel);

        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/HotelSearch', PesquisarHoteisCalloutOmnibeesFixtures.criarMockDeSucesso());

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        return multiStaticMock;
    }

    @isTest
    public static void verificarAlteracaoDisponivelTest()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        AlterarReservaOmnibeesUseCase alterar = new AlterarReservaOmnibeesUseCase(new DisponibilidadeHoteisOmnibeesCallout(), 
                                                                                  new ObterReservaOmnibeesCallout(), 
                                                                                  new AlterarReservaOmnibeesCallout(),
                                                                                  new PesquisarHoteisCalloutOmnibees());
        AlterarReservaOmnibeesUseCase.Entrada entrada = configurarEntrada();

        Test.startTest();
 
        AlterarReservaOmnibeesUseCase.Output output = alterar.alteracaoDisponivel(entrada);

        Test.stopTest();

        System.assert(String.isBlank(output.msgErro), 'Mensagem de Erro Preenchida: '+output.msgErro);
    }

    @isTest
    public static void cancelarAlteracaoReservaTest()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        AlterarReservaOmnibeesUseCase alterar = new AlterarReservaOmnibeesUseCase(new DisponibilidadeHoteisOmnibeesCallout(), 
                                                                                  new ObterReservaOmnibeesCallout(), 
                                                                                  new AlterarReservaOmnibeesCallout(),
                                                                                  new PesquisarHoteisCalloutOmnibees());
        AlterarReservaOmnibeesUseCase.Entrada entrada = configurarEntrada();

        Test.startTest();

        AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse = alterar.obterReserva(entrada);
        System.debug('obterReservaResponse na classe de teste >>> ' + obterReservaResponse);
        List<OmnibeesData.RoomRate> novosRoomRates = montarNovosRoomRates(obterReservaResponse);
 
        AlterarReservaOmnibeesCallout.Entrada entradaNova = alterar.iniciarAlteracao(entrada, obterReservaResponse, novosRoomRates);

        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesIgnore');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        alterar.confirmarOuCancelarAlteracao(entradaNova, false);

        Test.stopTest();

        System.assertEquals(entrada.numeroDaReserva, 'RES051263-1053', 'Numero Reserva diferente: '+entrada.numeroDaReserva);
    }

    @isTest
    public static void alteracaoReservaSucessoTest()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        Log log = new Log();
         AlterarReservaOmnibeesUseCase alterar = new AlterarReservaOmnibeesUseCase(new DisponibilidadeHoteisOmnibeesCallout(), 
                                                                                  new ObterReservaOmnibeesCallout(), 
                                                                                  new AlterarReservaOmnibeesCallout(),
                                                                                  new PesquisarHoteisCalloutOmnibees());

        AlterarReservaOmnibeesUseCase.ObterDisponibilidadeHoteisEntrada obterdisp = new AlterarReservaOmnibeesUseCase.ObterDisponibilidadeHoteisEntrada();
        AlterarReservaOmnibeesUseCase.Entrada entrada = configurarEntrada();
        entrada.alterarDatas = true;   

        Test.startTest();

        AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse = alterar.obterReserva(entrada);
        System.debug('obterReservaResponse na classe de teste >>> ' + obterReservaResponse);
        List<OmnibeesData.RoomRate> novosRoomRates = montarNovosRoomRates(obterReservaResponse);
 
        AlterarReservaOmnibeesCallout.Entrada entradaNova = alterar.iniciarAlteracao(entrada, obterReservaResponse, novosRoomRates);

        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesCommit');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        alterar.confirmarOuCancelarAlteracao(entradaNova, true);

        log.salvar();
        
        Test.stopTest();

        System.assertEquals(entrada.numeroDaReserva, 'RES051263-1053', 'Numero Reserva diferente: '+entrada.numeroDaReserva);
    }

    @isTest
    public static void alteracaoReservaFalhaTest()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        AlterarReservaOmnibeesUseCase alterar = new AlterarReservaOmnibeesUseCase(new DisponibilidadeHoteisOmnibeesCallout(), 
                                                                                  new ObterReservaOmnibeesCallout(), 
                                                                                  new AlterarReservaOmnibeesCallout(),
                                                                                  new PesquisarHoteisCalloutOmnibees());
        AlterarReservaOmnibeesUseCase.Entrada entrada = configurarEntrada();
        entrada.alterarDatas = true;   

        StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
        mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesFail');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);
        String msgRetorno;
        Test.startTest();
        try
        {
            AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse = alterar.obterReserva(entrada);
            System.debug('obterReservaResponse na classe de teste >>> ' + obterReservaResponse);
            List<OmnibeesData.RoomRate> novosRoomRates = montarNovosRoomRates(obterReservaResponse);
     
            AlterarReservaOmnibeesCallout.Entrada entradaNova = alterar.iniciarAlteracao(entrada, obterReservaResponse, novosRoomRates);
        }
        catch(Exception ex)
        {
            msgRetorno = ex.getMessage();
        }
        Test.stopTest();

        System.assertEquals(msgRetorno, Label.msgFalhaInicioAlteracaoDeReserva, 'Mensagem de Retorno diferente: '+msgRetorno);
    }
    @isTest
    public static void alteracaoReservaFalhaTest2()
    {
        MultiHttpCalloutMock multiStaticMock = multiStaticMockResource();
        AlterarReservaOmnibeesUseCase alterar = new AlterarReservaOmnibeesUseCase(new DisponibilidadeHoteisOmnibeesCallout(), 
                                                                                  new ObterReservaOmnibeesCallout(), 
                                                                                  new AlterarReservaOmnibeesCallout(),
                                                                                  new PesquisarHoteisCalloutOmnibees());
        AlterarReservaOmnibeesUseCase.Entrada entrada = configurarEntrada();
        entrada.alterarDatas = true;   

        String msgRetorno;
        Test.startTest();
        try
        {
            AlterarReservaOmnibeesUseCase.IObterReservaOmnibeesResponse obterReservaResponse = alterar.obterReserva(entrada);
            System.debug('obterReservaResponse na classe de teste >>> ' + obterReservaResponse);
            List<OmnibeesData.RoomRate> novosRoomRates = montarNovosRoomRates(obterReservaResponse);
     
            AlterarReservaOmnibeesCallout.Entrada entradaNova = alterar.iniciarAlteracao(entrada, obterReservaResponse, novosRoomRates);

            StaticResourceCalloutMock mockAlterarReserva = new StaticResourceCalloutMock();
            mockAlterarReserva.setStaticResource('PostAlterarReservaOmnibeesFail');
            multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResModify', mockAlterarReserva);
    
            Test.setMock(HttpCalloutMock.class, multiStaticMock);
            alterar.confirmarOuCancelarAlteracao(entradaNova, true);
        }
        catch(Exception ex)
        {
            msgRetorno = ex.getMessage();
        }
        Test.stopTest();

        System.assertEquals(msgRetorno, Label.msgFalhaFimAlteracaoDeReserva, 'Mensagem de Retorno diferente: '+msgRetorno);
    }    
}