/**
 * Classe Scheduler que realiza a execução do batch ApropriacaoAtivosExpiradosBatch
 * Atualmente o batch size está definido em 1 registro por lote.
 * Autor: Leonardo Barão
 * Data: 05/10/2023
 */
public class ApropriacaoAtivosExpiradosJob implements Schedulable {
    public void execute(SchedulableContext sc) {
        ApropriacaoAtivosExpiradosBatch batch = new ApropriacaoAtivosExpiradosBatch();
        Database.executeBatch(batch, 1);
    }
}