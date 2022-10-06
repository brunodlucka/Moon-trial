global class CriarPedidoReservaSAPScheduler implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {
    
    List<Resgate__c> resgates = new List<Resgate__c>();
    ResgateRepository resgateRepo = new ResgateRepository();

    global void execute(SchedulableContext sc) {
        System.debug('SchedulableContext ' );
        Database.executeBatch(this,20);
    }

    public List<Resgate__c> start(Database.BatchableContext bc) {
        System.debug('BatchableContext ');
        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasParaVerificarAsReservas();
        System.debug('diasArmazenamento ' + diasArmazenamento);
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);
        System.debug('dataDeValidacao ' + dataDeValidacao);
        resgates = resgateRepo.obterResgateDeReservasMontreal(dataDeValidacao);
        System.debug('resgates ' + resgates.size());
        return resgates;
    }

    public void execute(Database.BatchableContext bc, List<Resgate__c> scope) {
        try {
            system.debug('scope ' + scope);
            new GerarPedidoReservaSAPUseCase(scope).executar();

        }catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc){
    }
}