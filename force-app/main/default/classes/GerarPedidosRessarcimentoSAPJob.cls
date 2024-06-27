/**
 * Classe agendada loteada para integrar os pedidos de compra e venda no SAP dos resgates de ressarcimento que tiveram falha na integração pela trigger.
 * Autor: Leonardo Barão
 * Data: 25/06/2024
 */
public class GerarPedidosRessarcimentoSAPJob implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 20);
    }

    public List<Resgate__c> start(Database.BatchableContext bc) {
        return new ResgateRepository().obterResgatesDeRessarcimentoParaIntegracaoDePedidos();
    }

    public void execute(Database.BatchableContext bc, List<Resgate__c> resgates) {
        if (!resgates.isEmpty()) {
            new GerarPedidosRessarcimentoSAPUseCase(resgates).executarAutomatico();
        }
    }

    public void finish(Database.BatchableContext bc) {        
        System.debug('Job de integração de pedidos no SAP de ressarcimento finalizado com sucesso.');
    }
}