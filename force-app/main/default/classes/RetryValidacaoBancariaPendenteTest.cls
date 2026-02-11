@isTest
public class RetryValidacaoBancariaPendenteTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity oportunidade = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
    }

    @IsTest
    static void testScheduleRetry() {

        Opportunity oportunidade = TestUtils.obterPrimeiraOportunidadeEncontrada();

        Test.startTest();
            RetryValidacaoBancariaPendenteScheduler.scheduleRetry(oportunidade.Id, 1);
        Test.stopTest();
    }
}