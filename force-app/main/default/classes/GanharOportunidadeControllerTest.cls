@isTest
public class GanharOportunidadeControllerTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidadeEmAnaliseDeCredito(conta.Id, contato, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opp, 'Cartão de Crédito', true);
    }

    @isTest
    public static void deveGanharOportunidadePelaControllerTest() {
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();

        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/v1/ganhar-oportunidade/' + opp.Id;
        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        GanharOportunidadeController.ganharOportunidade();
        Test.stopTest();

        Account contaAtualizada = [SELECT Id, Type FROM Account LIMIT 1];
        Opportunity oppAtualizada = [SELECT Id, StageName FROM Opportunity LIMIT 1];
        SBQQ__Quote__c cotacaoAtualizada = [SELECT Id, SBQQ__StartDate__c FROM SBQQ__Quote__c LIMIT 1];

        Assert.isTrue(contaAtualizada.Type == AccountPickListsValues.CLIENTE);
        Assert.isTrue(oppAtualizada.StageName == OpportunityPickListsValues.FECHADOGANHO);
        Assert.isTrue(cotacaoAtualizada.SBQQ__StartDate__c == Date.today());
    }

    @isTest
    public static void deveFalharOGanhoDaOportunidadePelaControllerTest() {
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();

        request.requestUri = '/services/apexrest/v1/ganhar-oportunidade/fakeId';
        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        GanharOportunidadeController.ganharOportunidade();
        Test.stopTest();

        Assert.isTrue(RestContext.response.statusCode == StatusCode.INTERNAL_SERVER_ERROR);
    }
}