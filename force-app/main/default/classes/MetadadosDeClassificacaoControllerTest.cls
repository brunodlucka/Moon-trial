@isTest
public class MetadadosDeClassificacaoControllerTest {

    @TestSetup
    static void makeData(){
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        produto.Valor_Minimo__c = 0;
        produto.Valor_Maximo__c = 100;
        produto.SBQQ__SortOrder__c = 1;

        update produto;

        Id pricebookId = Test.getStandardPricebookId();
        Pricebook2 standardPricebook = new Pricebook2(
            Id = pricebookId,
            IsActive = true
        );
        update standardPricebook;

        PricebookEntry pb = TestUtils.criarPricebookEntry(standardPricebook.Id, produto, 30.0);
        insert pb;
    }

    @isTest 
    static void obterParametrosTest(){

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        request.httpMethod = 'GET';
        request.addHeader('Content-Type', 'application/json');
        request.requestUri = '/services/apexrest/v1/hoteis/metadadosclassificacao';
        RestContext.request = request;
        RestContext.response = response;
        test.startTest();
            MetadadosDeClassificacaoController.obterParametros();
        test.stopTest();

        System.AssertEquals(response.statusCode, 200);
    }
}