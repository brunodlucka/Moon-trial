@isTest
public class BuscaHoteisAtivosControllerTest {
    @TestSetup
    static void makeData(){

        Administracao_Hotelaria__c cidade = TestUtils.criarAdministracaoDeHotelaria(false);
        cidade.Ativo__c = true;
        cidade.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;
        insert cidade;

        Administracao_Hotelaria__c hotel = TestUtils.criarHotel(false, cidade);
        hotel.Amenidades__c = '{"RoomAmenities":[{"RoomAmenity":"Cofre","Code":"92"},{"RoomAmenity":"Internet Wireless","Code":"123"},{"RoomAmenity":"Frigobar","Code":"88"},{"RoomAmenity":"TV a Cabo","Code":"18"},{"RoomAmenity":"Ar Condicionado","Code":"2"},{"RoomAmenity":"220V","Code":"115"},{"RoomAmenity":"Banheiro privado","Code":"85"}],"HotelAmenities":[{"HotelAmenity":"Recepção 24 horas","Code":"1"},{"HotelAmenity":"Estacionamento Gratuito","Code":"42"},{"HotelAmenity":"Internet sem fio","Code":"10021"},{"HotelAmenity":"Wifi Gratuito","Code":"10007"}]}';
        insert hotel;

        Amenidade__c amenidadeNormalizada = new Amenidade__c();
        amenidadeNormalizada.RecordTypeId = AmenidadeTipoDeRegistro.HOTEL_NORMALIZADO;
        amenidadeNormalizada.Name = 'Wifi';
        insert amenidadeNormalizada;

        Amenidade__c amenidade = new Amenidade__c();
        amenidade.RecordTypeId = AmenidadeTipoDeRegistro.HOTEL;
        amenidade.Codigo__c = 10007;
        amenidade.Name = 'Wifi Gratuito';
        amenidade.AmenidadeNormalizada__c = amenidadeNormalizada.Id;
        insert amenidade;

    }

    @isTest
    static void BuscaPorHotelSucessoTest(){

        Administracao_Hotelaria__c hotel = [SELECT Id FROM Administracao_Hotelaria__c WHERE RecordType.DeveloperName = 'Hoteis' LIMIT 1];

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/buscaHoteisAtivos';
        request.params.put('Id', hotel.Id);
        request.params.put('tipoId', 'Hotel');
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            BuscaHoteisAtivosController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 200);
        
    }

    @isTest
    static void BuscaComParametroVazioTest(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/buscaHoteisAtivos';
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            BuscaHoteisAtivosController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 400);
        
    }

    @isTest
    static void BuscaPorHotelSemRegistrosTest(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/buscaHoteisAtivos';
        request.params.put('Id', 'Teste');
        request.params.put('tipoId', 'Cidade');
        RestContext.request = request;
        RestContext.response = response;

        test.startTest();
            BuscaHoteisAtivosController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 404);
        
    }
}