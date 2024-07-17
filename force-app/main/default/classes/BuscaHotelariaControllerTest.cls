@isTest
public class BuscaHotelariaControllerTest {
    
    @TestSetup
    static void makeData(){

        List<Sinonimo__c> sinonimoList = new List<Sinonimo__c>();

        Administracao_Hotelaria__c administracaoHotelaria = TestUtils.criarAdministracaoDeHotelaria(false);
        administracaoHotelaria.Ativo__c = true;
        insert administracaoHotelaria;

        for (Integer i = 0; i < 31; i++) {

            Sinonimo__c sinonimo = TestUtils.criarSinonimo(false, administracaoHotelaria.Id);
            sinonimo.Ativo__c = true;
            sinonimoList.add(sinonimo);
        }
        insert sinonimoList;
    }

    @isTest
    static void BuscaHotelariaControllerSucessoTest(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/buscaHotelaria';
        request.params.put('searchText', 'Sao');
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            BuscaHotelariaController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 200);
        
    }
    @isTest
    static void BuscaHotelariaControllerErroChaveTest(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/buscaHotelaria';
        request.params.put('searchText', null);
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            BuscaHotelariaController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 400);
        
    }
    @isTest
    static void BuscaHotelariaControllerNaoEncontradoTest(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/buscaHotelaria';
        request.params.put('searchText', 'Teste');
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            BuscaHotelariaController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 404);
        
    }


}