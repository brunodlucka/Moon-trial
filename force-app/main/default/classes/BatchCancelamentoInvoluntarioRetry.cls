public class BatchCancelamentoInvoluntarioRetry implements Database.Batchable<sObject>, Database.AllowsCallouts {

    AccountRepository contaRepo;
    ItemDeManutencaoRepository itemRepo;
    List<SObject> eventList;

    public BatchCancelamentoInvoluntarioRetry() {
        this.contaRepo = new AccountRepository();
        this.itemRepo = new ItemDeManutencaoRepository();
        this.eventList = new List<SObject>();
    }

    public List<Account> start(Database.BatchableContext bc) {
        List<Account> contas = contaRepo.obterContasParaReprocessamentoDeCancelamentoInvoluntario();
        return contas;
    }

    public void execute(Database.BatchableContext bc, List<Account> contas) {

        Set<Id> contaIds = new Set<Id>();
        for (Account conta : contas) {
            contaIds.add(conta.Id);
            conta.Cancelamento_Involuntario_Retry__c = false;            
        }

        List<Item_de_manutencao__c> itens = itemRepo.obterItensParaReprocessamento(contaIds);

        for (Item_de_manutencao__c item : itens) {
            CancelamentoAsync__e eventRow = new CancelamentoAsync__e();
            eventRow.AssinaturaId__c = item.Assinatura__c;
            eventRow.CasoId__c = item.Caso__c;
            this.eventList.add(eventRow);

            item.Cancelamento_Involuntario_Retry__c = false;
        }

        update contas;
        update itens;

        if (!this.eventList.isEmpty()) EventBus.publish(this.eventList);
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Batch Finalizado');        
    }
}