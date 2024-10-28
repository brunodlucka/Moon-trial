@isTest
public class CarrinhoWebhookControllerTest { 
   
    @TestSetup
    static void makeData(){ 

        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-25", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';

        CarrinhoReserva__c carrinho = new CarrinhoReserva__c();
        carrinho.DataExpiracao__c   = System.today().addDays(1);
        carrinho.DadosConsulta__c   = dadosConsulta;
        carrinho.Token__c           = '436815f2-41ac-4366-9461-715b87913ec2';

        insert carrinho;
    }

    @isTest
    static void CarrinhoWebhookControllerSucessoGET(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/carrinho';
        request.params.put('token', '436815f2-41ac-4366-9461-715b87913ec2');
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            CarrinhoWebhookController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 200);
        
    }

    @isTest
    static void CarrinhoWebhookControllerErroGET(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/carrinho';
        request.params.put('token', '');
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            CarrinhoWebhookController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 400);
        
    }

    @isTest
    static void CarrinhoWebhookControllerNaoEncontradoGET(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/carrinho';
        request.params.put('token', '436815f2-41ac-4366-9461-715b87913ec3');
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            CarrinhoWebhookController.obterRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 404);
        
    }

    @isTest
    static void CarrinhoWebhookControllerSucessoPOST(){
        
        String dadosConsulta = '{ "checkIn": "2024-09-25", "checkOut": "2024-09-25", "quartos": [ { "quantidadeAdultos": 0, "menores": [ 0 ], "codigoQuarto": 0 } ], "codigoHotel": 0 }';

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/carrinho';
        request.params.put('token', '436815f2-41ac-4366-9461-715b57913ec2');

        request.requestBody = Blob.valueOf(dadosConsulta);

        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            CarrinhoWebhookController.criarAtualizarRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 200);
        
    }

    @isTest
    static void CarrinhoWebhookControllerErroPOST(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/carrinho';
        request.params.put('token', '436815f2-41ac-4366-9461-715b87913ec2');
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            CarrinhoWebhookController.criarAtualizarRegistros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 400);
        
    }
}