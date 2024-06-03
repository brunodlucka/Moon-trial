/**
 * Classe fábrica de objetos de teste de Tarefa. 
 * Autor: Leonardo Barão
 * Data: 21/05/2024
 */
@isTest
public without sharing class TaskTestFactory {
    public static Task criar(Boolean persistir) {
        Task tarefa = new Task(
            Subject = 'Email'
        );

        if (persistir) { insert tarefa; }

        return tarefa;
    }

    public static Task obterPrimeiro() {
        return [SELECT Id, Subject FROM Task LIMIT 1];
    }    

    public static List<Task> obterTodos() {
        return [SELECT Id, Subject FROM Task];
    }
}