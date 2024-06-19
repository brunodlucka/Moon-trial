global class CriarPedidoReservaSAPScheduler implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {
    global void execute(SchedulableContext sc) {
        Database.executeBatch(this, 20);
    }

    public List<Resgate__c> start(Database.BatchableContext bc) {
        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasParaVerificarAsReservas();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);

        List<Resgate__c> resgates = new ResgateRepository().obterResgateDeReservasMontreal(dataDeValidacao);
        System.debug('Quantidade de Resgates que serão integrados no SAP pelo JOB: ' + resgates.size());
        return resgates;
    }

    public void execute(Database.BatchableContext bc, List<Resgate__c> scope) {
        try {
            new GerarPedidoReservaSAPUseCase(scope).executar();
        } catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { }
}