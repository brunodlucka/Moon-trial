@isTest
public class TaskRepositoryTest {
    
    @TestSetup
    static void makeData() {
        Lead lead = LeadTestFactory.criar(true);

        Task tarefa = TaskTestFactory.criar(false);
        tarefa.DataVencimento__c = Datetime.now().addDays(5);
        tarefa.WhoId = lead.Id;
        insert tarefa;
    }

    @isTest
    public static void obterQtdDeTarefasFuturasDeLeadPorProprietarioTest() {
        Test.startTest();
        List<AggregateResult> aggResults = new TaskRepository().obterQtdDeTarefasFuturasDeLeadPorProprietario(new Set<Id> { UserInfo.getUserId() });
        Test.stopTest();

        Assert.isTrue(!aggResults.isEmpty());
    }
}