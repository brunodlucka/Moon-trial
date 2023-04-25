global class CriarPedidoCompraReservaSAPScheduler implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {

    List<Resgate__c> resgates = new List<Resgate__c>();
    ResgateRepository resgateRepo = new ResgateRepository();

    global void execute(SchedulableContext sc) {
        System.debug('SchedulableContext ');
        Database.executeBatch(this,20);
    }

    public List<Resgate__c> start(Database.BatchableContext bc) {
        System.debug('BatchableContext ');

        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasParaVerificarAsReservas();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);
        resgates = resgateRepo.obterResgateDeReservasMontreal(dataDeValidacao);
        
        System.debug('diasArmazenamento ' + diasArmazenamento);
        System.debug('dataDeValidacao ' + dataDeValidacao);
        System.debug('resgates para gerar pedido de compra ' + resgates.size());
        
        return resgates;
    }

    public void execute(Database.BatchableContext bc, List<Resgate__c> scope) {
        try {
            System.debug('scope ' + scope);
            new GerarPedidoCompraReservaSAPUseCase(scope).executar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { }
}