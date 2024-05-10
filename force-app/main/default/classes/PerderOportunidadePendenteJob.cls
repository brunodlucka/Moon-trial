/**
 * Classe Scheduler que realiza a execução do batch PerderOportunidadePendenteBatch.
 * Atualmente o batch size está definido em 1 registro por lote.
 * Autor: Leonardo Barão
 * Data: 12/04/2024
 */
public class PerderOportunidadePendenteJob implements Schedulable {
    public void execute(SchedulableContext sc) {
        PerderOportunidadePendenteBatch batch = new PerderOportunidadePendenteBatch();
        Database.executeBatch(batch, 1);
    }
}