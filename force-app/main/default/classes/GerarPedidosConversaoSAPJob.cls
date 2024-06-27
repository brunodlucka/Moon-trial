/**
 * Classe agendada loteada para integrar os pedidos de compra e venda no SAP dos resgates de conversão que tiveram falha na integração pela trigger.
 * Autor: Leonardo Barão
 * Data: 25/06/2024
 */
public class GerarPedidosConversaoSAPJob implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 20);
    }

    public List<Resgate__c> start(Database.BatchableContext bc) {
        System.debug('entrou no start...');
        return new ResgateRepository().obterResgatesDeConversaoParaIntegracaoDePedidos();
    }

    public void execute(Database.BatchableContext bc, List<Resgate__c> resgates) {
        System.debug('entrou no execute...');
        System.debug(resgates);

        if (!resgates.isEmpty()) {
            new GerarPedidosConversaoSAPUseCase(resgates).executarAutomatico();
        }
    }

    public void finish(Database.BatchableContext bc) {        
        System.debug('Job de integração de pedidos no SAP de conversão finalizado com sucesso.');
    }
}