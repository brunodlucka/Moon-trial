@isTest
public class CancelarReservaOmnibeesControllerTest {

    private static final String MSG_ERRO = 'Ocorreu um erro inesperado. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    @TestSetup
    public static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Administracao_de_Assuntos__c assunto = criarAssunto();
        insert assunto;
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c admHotelariaCidade = TestUtils.criarAdministracaoDeHotelaria(false);
        admHotelariaCidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert admHotelariaCidade;

        Administracao_Hotelaria__c admHotelariaHotel = TestUtils.criarHotel(true, admHotelariaCidade);

        Resgate__c reserva = TestUtils.criarReserva(true, conta, caso, admHotelariaHotel);

        List<Request_Parameters__c> requests = new List<Request_Parameters__c>();

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ObterReservasDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetBookings';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'CancelarReservaDeHotelOmnibees';
        request.Endpoint__c = '/api/Pull/SendHotelResCancel';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        requests.add(request);

        request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        requests.add(request);

        insert requests;
    }

    @isTest
    public static void executarTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockObterReserva = new StaticResourceCalloutMock();
        mockObterReserva.setStaticResource('PostObterReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/GetBookings', mockObterReserva);

        StaticResourceCalloutMock mockCancelarReserva = new StaticResourceCalloutMock();
        mockCancelarReserva.setStaticResource('PostCancelarReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResCancel', mockCancelarReserva);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        Test.startTest();
        CancelarReservaOmnibeesController.SaidaDTO saida = CancelarReservaOmnibeesController.executar(reserva.Id, true, 0);
        Test.stopTest();

        System.assertEquals(true, saida.cancelouComSucesso, 'Deveria ter cancelado a reserva com sucesso');
        System.assertEquals(null, saida.descricaoDoErro, 'A descrição do erro deveria ter sido nula');
    }

    @isTest
    public static void verificarTipoDeCancelamentoSemMultaTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();
        reserva.Check_in__c = Datetime.now().addDays(10);
        reserva.Data_Cancelamento_Gratis__c = Date.today().addDays(9);
        update reserva;

        CancelarReservaOmnibeesController.SaidaDTO saida = CancelarReservaOmnibeesController.verificarTipoDeCancelamento(reserva.Id);

        System.assertEquals(null, saida.cancelamentoBloqueado, 'Deveria ser nulo');
        System.assertEquals(false, saida.cancelamentoComMulta,'O cancelamento não deveria ter multa');
    }

    @isTest
    public static void verificarTipoDeCancelamentoComMultaTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();
        reserva.Check_in__c = Datetime.now().addDays(10);
        reserva.Data_Cancelamento_Gratis__c = Date.today().addDays(-1);
        update reserva;

        CancelarReservaOmnibeesController.SaidaDTO saida = CancelarReservaOmnibeesController.verificarTipoDeCancelamento(reserva.Id);

        System.assertEquals(null, saida.cancelamentoBloqueado, 'Deveria ser nulo');
        System.assertEquals(true, saida.cancelamentoComMulta,'O cancelamento deveria ter multa');
    }

    @isTest
    public static void verificarTipoDeCancelamentoBloqueadoTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        CancelarReservaOmnibeesController.SaidaDTO saida = CancelarReservaOmnibeesController.verificarTipoDeCancelamento(reserva.Id);

        System.assertEquals(true, saida.cancelamentoBloqueado, 'O cancelamento deveria ser bloqueado');
        System.assertEquals(null, saida.cancelamentoComMulta, 'Deveria ser nulo');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();
        reserva.Numero_da_reserva__c = null;
        update reserva;

        Test.startTest();
        CancelarReservaOmnibeesController.SaidaDTO saida = CancelarReservaOmnibeesController.executar(reserva.Id, true, 0);
        Test.stopTest();

        System.assertEquals(false, saida.cancelouComSucesso, 'Não deveria ter cancelado a reserva');
        System.assertEquals(MSG_ERRO, saida.descricaoDoErro, 'A descrição do erro deveria ter sido essa');

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    public static void cenarioExcecaoAoVerificarTipoDeCancelamentoTest() {
        CancelarReservaOmnibeesController.SaidaDTO saida = CancelarReservaOmnibeesController.verificarTipoDeCancelamento(null);

        System.assertEquals(null, saida.cancelamentoBloqueado, 'Deveria ser nulo');
        System.assertEquals(null, saida.cancelamentoComMulta, 'Deveria ser nulo');

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    public static void deveObterQuantidadeDeDiariasUtilizadasTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        Test.startTest();
        Integer qtdDiariasUtilizadas = CancelarReservaOmnibeesController.obterQuantidadeDeDiariasUtilizadas(reserva.Id);
        Test.stopTest();

        Assert.isNotNull(qtdDiariasUtilizadas);
    }

    @isTest
    public static void deveObterValorPagoComplementoTest() {
        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockBills = new StaticResourceCalloutMock();
        mockBills.setStaticResource('GetBillsResource');
        mockBills.setStatusCode(200);
        multiStaticMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=status=paid+AND+subscription_id=566857&per_page=50', mockBills);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Test.startTest();
        CancelarReservaOmnibeesController.RetornoValorPagoDTO retorno = CancelarReservaOmnibeesController.obterValorPagoComplemento('799523', reserva.Conta__r.Id_Assinatura_Vindi__c, reserva.Conta__c);
        Test.stopTest();

        System.assertEquals(Datetime.now().addMonths(12).format('dd/MM/yyyy'), retorno.dataValidadeCreditoFormatada, 'A data validade deve ser a data atual + 12 meses');
        System.assert(retorno.valorPagoComplemento > 0, 'O valor pago de complemento deve ser maior que 0');
    }


    //--------------------- métodos auxiliares ------------------------//

    private static Administracao_de_Assuntos__c criarAssunto() {
        Administracao_de_Assuntos__c assunto = new Administracao_de_Assuntos__c();
        assunto.Tipo_de_registro__c = 'Geral';
        assunto.Categoria__c = 'Solicitação';
        assunto.Tema__c = 'Reserva';
        assunto.Status_inicial__c = CasePickListsValues.NOVO;
        assunto.Nivel_de_atendimento__c = CasePickListsValues.PRIMEIRO_NIVEL;
        assunto.Id_externo__c = 'AS-0017';
        assunto.Segmentacao_URA__c = 'Ouvidoria';

        return assunto;
    }
}