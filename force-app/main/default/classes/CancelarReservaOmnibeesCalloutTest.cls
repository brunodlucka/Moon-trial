@isTest
public class CancelarReservaOmnibeesCalloutTest {

    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'CancelarReservaDeHotelOmnibees';
        request.Endpoint__c = '/api/Pull/SendHotelResCancel';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;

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
    }

    @isTest
    public static void cancelarReservaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostCancelarReservaOmnibeesResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();
        
        CancelarReservaOmnibeesUseCase.ParametrosCancelamento parametros = new CancelarReservaOmnibeesUseCase.ParametrosCancelamento (
            new DetalhesDoHotelStub(), 'RES040380-1054');

        CancelarReservaOmnibeesCallout callout = new CancelarReservaOmnibeesCallout(new Log());

        Test.startTest();
        CancelarReservaOmnibeesCallout.SendHotelResCancelResponse resposta = callout.cancelar(parametros);
        callout.salvarLog(reserva.Id);
        Integer quantidadeDeCalloutEnviados = Limits.getCallouts();
        Test.stopTest();

        System.assertEquals(0, resposta.obterStatus());
        System.assertEquals(0.0, resposta.obterCustoDoCancelamento());
        System.assertEquals(null, resposta.obterDescricaoDoErro());
        System.assertEquals(true, resposta.cancelouReservaComSucesso());

        System.assertEquals(1, quantidadeDeCalloutEnviados);
    }

    @isTest
    public static void erroAoCancelarReservaTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('PostCancelarReservaOmnibeesFailResource');
        Test.setMock(HttpCalloutMock.class, mock);

        Resgate__c reserva = TestUtils.obterPrimeiraReservaEncontrada();

        CancelarReservaOmnibeesUseCase.ParametrosCancelamento parametros = new CancelarReservaOmnibeesUseCase.ParametrosCancelamento (
            new DetalhesDoHotelStub(), 'RES040380-10aa');

        CancelarReservaOmnibeesCallout callout = new CancelarReservaOmnibeesCallout(new Log());

        Test.startTest();
        CancelarReservaOmnibeesCallout.SendHotelResCancelResponse resposta = callout.cancelar(parametros);
        callout.salvarLog(reserva.Id);
        Integer quantidadeDeCalloutEnviados = Limits.getCallouts();
        Test.stopTest();

        System.assertEquals(1, resposta.obterStatus());
        System.assertEquals(null, resposta.obterCustoDoCancelamento());
        System.assertEquals('Cancellation process failed: Cannot cancel reservation. Verification data is not valid.', resposta.obterDescricaoDoErro());
        System.assertEquals(false, resposta.cancelouReservaComSucesso());

        System.assertEquals(1, quantidadeDeCalloutEnviados);
    }


    //--------------------- métodos e classes auxiliares ------------------------//

    public static Administracao_de_Assuntos__c criarAssunto() {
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

    public class DetalhesDoHotelStub implements CancelarReservaOmnibeesUseCase.IDetalhesDaReserva {

        public Integer obterCodigoDoHotel() {return 1054;}
        public Datetime obterDataDeCheckIn() {return Date.today().addDays(5);}
        public Datetime obterDataDeCheckOut() {return Date.today().addDays(10);}
    }
}