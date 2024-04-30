@isTest
public class TaskTriggerHandlerTest {
    
    @isTest
    public static void deveRealizarAsAtribuicoesNaTarefaComSucessoTest() {
        Test.startTest();
        Task tarefa = new Task(
            Subject = 'Chamada/Whatsapp',
            Type = 'Call',
            DataVencimento__c = Datetime.now()
        );
        insert tarefa;
        Test.stopTest();

        Task tarefaCriada = [SELECT Id, RecordTypeId, ActivityDate FROM Task LIMIT 1];

        Assert.areEqual(TarefaTipoDeRegistro.CHAMADA, tarefaCriada.RecordTypeId);
        Assert.areEqual(Date.today(), tarefaCriada.ActivityDate);
    }
}