@IsTest
private class ValidaCupomAtivoControllerTest {

    @TestSetup
    static void setup() {
        // Cria cupom válido
        Cupom__c cupomValido = new Cupom__c(
            Name = 'CUPOMVALIDO',
            Validade__c = System.today().addDays(5),
            ProdutosPermitidos__c = 'Black Duplo;Conforto Duplo;Taxa de Adesão',
            Qntde_desconto__c = 10,
            QuantidadeMinimaDeDiarias__c = 2
            
        );
        insert cupomValido;

        // Cria cupom expirado
        Cupom__c cupomExpirado = new Cupom__c(
            Name = 'CUPOMEXPIRADO',
            Validade__c = System.today().addDays(-1),
            ProdutosPermitidos__c = 'Premium Duplo;Premium Família;Taxa de Adesão',
            Qntde_desconto__c = 10,
            QuantidadeMinimaDeDiarias__c = 2
        );
        insert cupomExpirado;
    }

    @IsTest
    static void testCupomValido() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/validaCupomAtivo/';
        req.httpMethod = 'GET';
        req.params.put('cupom','CUPOMVALIDO');
        req.params.put('produto','Black Duplo');
        req.params.put('diarias','3');

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ValidaCupomAtivoController.validarCupom();
        Test.stopTest();

        System.assertEquals(200, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody.toString().contains('"is_valid":true'));
    }

    @IsTest
    static void testCupomExpirado() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/validaCupomAtivo/';
        req.httpMethod = 'GET';
        req.params.put('cupom','CUPOMEXPIRADO');
        req.params.put('produto','Premium Duplo');
        req.params.put('diarias','3');

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ValidaCupomAtivoController.validarCupom();
        Test.stopTest();

        System.assertEquals(404, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody.toString().contains('Cupom não aplicável: cupom expirado'));
    }

    @IsTest
    static void testProdutoNaoPermitido() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/validaCupomAtivo/';
        req.httpMethod = 'GET';
        req.params.put('cupom','CUPOMVALIDO');
        req.params.put('produto','Premium Duplo'); // Produto não permitido no cupom válido
        req.params.put('diarias','3');

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ValidaCupomAtivoController.validarCupom();
        Test.stopTest();

        System.assertEquals(422, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody.toString().contains('produto não permitido'));
    }

    @IsTest
    static void testDiariasInsuficientes() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/validaCupomAtivo/';
        req.httpMethod = 'GET';
        req.params.put('cupom','CUPOMVALIDO');
        req.params.put('produto','Black Duplo');
        req.params.put('diarias','1'); // Menor que QuantidadeMinimaDeDiarias__c = 2

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ValidaCupomAtivoController.validarCupom();
        Test.stopTest();

        System.assertEquals(422, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody.toString().contains('diárias insuficientes'));
    }

    @IsTest
    static void testParametroObrigatorioFaltando() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/validaCupomAtivo/';
        req.httpMethod = 'GET';
        req.params.put('cupom','CUPOMVALIDO');
        // Produto faltando
        req.params.put('diarias','3');

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ValidaCupomAtivoController.validarCupom();
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals('{"message":"Parâmetro \\"produto\\" é obrigatório","is_valid":false}',RestContext.response.responseBody.toString());
    }

    @IsTest
    static void testCupomNaoEncontrado() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/validaCupomAtivo/';
        req.httpMethod = 'GET';
        req.params.put('cupom','CUPOMINEXISTENTE');
        req.params.put('produto','Black Duplo');
        req.params.put('diarias','3');

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ValidaCupomAtivoController.validarCupom();
        Test.stopTest();

        System.assertEquals(404, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody.toString().contains('Cupom não encontrado'));
    }
}
