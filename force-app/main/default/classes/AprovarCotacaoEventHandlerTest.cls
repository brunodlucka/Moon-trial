@isTest
public class AprovarCotacaoEventHandlerTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.DEBITO_CONTA, false);
        cotacao.SBQQ__Status__c = QuotePickListsValues.DRAFT;
        insert cotacao;
    }

    @isTest 
    public static void deveRegistrarEventoDePlataformaAprovarCotacaoComSucesso() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();

        Aprovar_cotacao_Event__e event = new Aprovar_cotacao_Event__e();
        event.Cotacao_ID__c = cotacao.Id;

        Test.startTest();
        Database.SaveResult saveResult = EventBus.publish(event);
        Test.stopTest();

        Assert.isTrue(saveResult.isSuccess());
    }
}