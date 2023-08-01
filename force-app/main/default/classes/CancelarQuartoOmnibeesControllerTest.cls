@isTest
public class CancelarQuartoOmnibeesControllerTest {

    @TestSetup
    public static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Administracao_Hotelaria__c localizacao = TestUtils.criarAdministracaoDeHotelaria(true);
        Administracao_Hotelaria__c hotel = TestUtils.criarHotel(true, localizacao);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.Valor__c = 1000;
        resgate.Administracao_Hotelaria__c = hotel.Id;
        resgate.Numero_da_reserva__c = 'RES000001';
        resgate.Check_in__c = Datetime.now().addDays(30);
        resgate.Check_out__c = Datetime.now().addDays(31);
        insert resgate;

        Item_de_resgate__c item = TestUtils.criarQuartoDaReserva(false, resgate);
        item.IndexNumber__c = 'RES000001/1';
        item.Valor__c = 1000;
        item.Status__c = ItemDeResgatePickListsValues.STATUS_CONFIRMADO;
        insert item;

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'CancelarReservaDeHotelOmnibees';
        request.Endpoint__c = '/api/Pull/SendHotelResCancel';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;
    }

    @isTest
    public static void deveCancelarQuartoOmnibeesSucessoTest() {
        MultiHttpCalloutMock multiStaticMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockCancelar = new StaticResourceCalloutMock();
        mockCancelar.setStaticResource('PostCancelarReservaOmnibeesResource');
        multiStaticMock.addRequestMock('callout:Omnibees/api/Pull/SendHotelResCancel', mockCancelar);

        Test.setMock(HttpCalloutMock.class, multiStaticMock);

        Item_de_resgate__c itemDeResgate = obterItemDeResgate();
        List<String> itensDeResgateIds = new List<String> { itemDeResgate.Id };

        Test.startTest();
        Boolean retorno = CancelarQuartoOmnibeesController.cancelarQuartoOmnibees(itensDeResgateIds);
        Test.stopTest();

        Assert.isTrue(retorno);
    }

    @isTest
    public static void deveFalharOCancelamentoDeQuartoNaOmnibeesTest() {
        Boolean except = false;

        Test.startTest();
        try {
            Boolean retorno = CancelarQuartoOmnibeesController.cancelarQuartoOmnibees(null);
        } catch (Exception ex) {
            except = true;
        }
        Test.stopTest();

        Assert.isTrue(except);
    }

    private static Item_de_resgate__c obterItemDeResgate() {
        return [SELECT Id, Status__c FROM Item_de_resgate__c LIMIT 1];
    }
}