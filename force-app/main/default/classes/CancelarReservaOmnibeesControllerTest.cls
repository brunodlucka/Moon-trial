@isTest
public class CancelarReservaOmnibeesControllerTest {

    private static final String MSG_ERRO = 'Ocorreu um erro inesperado. Por favor, tente novamente ou entre em contato com o administrador do sistema.';

    @TestSetup
    public static void criarDados() {

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Administracao_de_Assuntos__c assunto = criarAssunto();
        insert assunto;
        Case casoCancelamento = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c reserva = criarReserva();
        insert reserva;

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

        CancelarReservaOmnibeesController.FlowInput input = new CancelarReservaOmnibeesController.FlowInput();
        input.numeroDaReserva = obterReserva().Numero_da_reserva__c;
        input.casoCancelamentoId = TestUtils.obterPrimeiroCasoEncontrado().Id;

        Test.startTest();
        List<CancelarReservaOmnibeesController.FlowOutput> outputs = CancelarReservaOmnibeesController.executar(new List<CancelarReservaOmnibeesController.FlowInput>{input});
        Test.stopTest();

        System.assertEquals(true, outputs[0].cancelouComSucesso, 'Deveria ter cancelado a reserva com sucesso');
        System.assertEquals(0.0, outputs[0].custoDoCancelamento, 'O cancelamento deveria ter sido gratuito');
        System.assertEquals(null, outputs[0].descricaoDoErro, 'A descrição do erro deveria ter sido nula');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        List<CancelarReservaOmnibeesController.FlowOutput> outputs = CancelarReservaOmnibeesController.executar(new List<CancelarReservaOmnibeesController.FlowInput>());

        System.assertEquals(false, outputs[0].cancelouComSucesso, 'Não deveria ter cancelado a reserva');
        System.assertEquals(null, outputs[0].custoDoCancelamento, 'O cancelamento deveria ter sido nulo');
        System.assertEquals(MSG_ERRO, outputs[0].descricaoDoErro, 'A descrição do erro deveria ter sido essa');

        Log__c log = [SELECT Id, Name, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO LIMIT 1];
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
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

    private static Resgate__c criarReserva() {
        Resgate__c resgate = new Resgate__c();
        resgate.Numero_da_reserva__c = 'RES040380-1054';
        resgate.RecordTypeId = ConfiguracaoEmpresaUtils.RESERVA_RESGATE_RT;
        resgate.Status__c = ResgatePickListsValues.CONFIRMADO;

        return resgate;
    }

    private static Resgate__c obterReserva() {
        return [SELECT Id, Numero_da_reserva__c FROM Resgate__c LIMIT 1];
    }
}