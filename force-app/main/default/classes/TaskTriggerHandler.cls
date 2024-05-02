/**
 * TriggerHandler do objeto de Tarefa (Task).
 * Autor: Leonardo Barão
 * Data: 30/04/2024
 */
public class TaskTriggerHandler {
    public Map<Id, Task> oldRecordMap;
    public List<Task> newRecordList;

    public TaskTriggerHandler() {
        this.oldRecordMap = new Map<Id, Task>();
        this.newRecordList = new List<Task>();
    }

    public void onBeforeInsert() {
        for (Task tarefa : this.newRecordList) {
            tarefa.RecordTypeId = tarefa.Type == 'Call' ? TarefaTipoDeRegistro.CHAMADA : TarefaTipoDeRegistro.GERAL;

            if (tarefa.DataVencimento__c != null && tarefa.ActivityDate == null) {
                tarefa.ActivityDate = tarefa.DataVencimento__c.date();
            }
        }
    }
}