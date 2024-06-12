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
        Lead lead = LeadTestFactory.obterPrimeiro();

        Test.startTest();
        Set<Id> leadsComTarefasFuturasIds = new TaskRepository().obterLeadsComTarefasFuturas(new Set<Id> { lead.Id });
        Test.stopTest();

        Assert.isFalse(leadsComTarefasFuturasIds.isEmpty());
    }

    @isTest
    public static void obterTasksPorLeadIdsTest() {
        Lead lead = LeadTestFactory.obterPrimeiro();

        Test.startTest();
            List<Task> taskList = new TaskRepository().obterTasksPorLeadIds(new Set<Id> { lead.Id });
        Test.stopTest();
    }
}