public class FilaRepository extends AbstractRepository {
    public QueueSobject obterFila(String nomeDaFila) {
        return [SELECT QueueId FROM QueueSobject WHERE Queue.Name =: nomeDaFila LIMIT 1];
    }

    public QueueSobject obterFilaMessagingSession(String nomeDaFila) {
        return [SELECT QueueId FROM QueueSobject WHERE Queue.Name =: nomeDaFila AND SobjectType = 'MessagingSession' LIMIT 1];
    }
}