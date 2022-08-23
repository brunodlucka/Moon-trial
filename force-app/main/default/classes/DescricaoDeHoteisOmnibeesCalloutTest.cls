@isTest
public class DescricaoDeHoteisOmnibeesCalloutTest {
    
    @TestSetup
    public static void criarDados() {
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ObterDescricaoDeHoteisOmnibees';
        request.Endpoint__c = '/api/Pull/GetHotelDescriptiveInfo';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 120000;
        request.Named_Credential__c = 'Omnibees';
        insert request;
    }

    @isTest
    public static void obterDescricaoDeHoteisTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('ObterDescricaoDeHoteisOmnibeesResource');
        Test.setMock(HttpCalloutMock.class, mock);

        DescricaoDeHoteisOmnibeesCallout callout = new DescricaoDeHoteisOmnibeesCallout(new Log());

        Test.startTest();
        DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveInfoResponse response = callout.obter(new RequisicaoStub());
        callout.salvarLog();
        Test.stopTest();

        System.assert(response.EchoToken != null, 'Deveria ser diferente de nulo');
        System.assert(response.TimeStamp != null, 'Deveria ser diferente de nulo');

        System.assertEquals('Luxo Premier - Cama Casal', response.obterDescricaoQuartos()[0].obterDescriptiveText(), 'A descrição deveria ser "Luxo Premier - Cama Casal"');
        System.assertEquals(2, response.obterDescricaoQuartos()[0].obterMaxOccupancy(), 'A capacidade máxima deveria ser 2 pessoas');
        System.assertEquals(2989, response.obterDescricaoQuartos()[0].obterIdQuarto(), 'O id do quarto deveria ser 2989');
        System.assertEquals('Ar Condicionado', response.obterDescricaoQuartos()[0].obterRoomAmenities()[0], 'A comodidade deveria ser "Ar Condicionado"');
        System.assert(!response.obterDescricaoQuartos()[0].obterDescription().isEmpty(), 'A lista não deveria ser vazia');

        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/12592.jpg', response.obterUrlsDeImagensDoHotel()[0], 'A url da imagem deveria ser essa');
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/14200.jpg', response.obterUrlsDeImagensDoHotel()[1], 'A url da imagem deveria ser essa');
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/14201.jpg', response.obterUrlsDeImagensDoHotel()[2], 'A url da imagem deveria ser essa');
        System.assertEquals('https://imageserviceV1-cert.omnibees.com/Images/1054/Property/17166.jpg', response.obterUrlsDeImagensDoHotel()[3], 'A url da imagem deveria ser essa');
    }

    @isTest
    public static void hotelNaoEncontradoNaoDeveRetornarDescricaoTest() {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('DescricaoNaoEncontradaOmnibeesResource');
        Test.setMock(HttpCalloutMock.class, mock);

        DescricaoDeHoteisOmnibeesCallout callout = new DescricaoDeHoteisOmnibeesCallout(new Log());

        Test.startTest();
        DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveInfoResponse response = callout.obter(new RequisicaoStub());
        callout.salvarLog();
        Test.stopTest();

        System.assert(response.obterDescricaoQuartos().isEmpty(), 'Deveria retornar uma lista vazia');
    }

    // classes auxiliares
    public class RequisicaoStub implements ObterDescricaoHoteisOmnibeesUseCase.IRequisicao {

        public Integer getCodigoDoHotel() {
            return 1054;
        }
    }
}