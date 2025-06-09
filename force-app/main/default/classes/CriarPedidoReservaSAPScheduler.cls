global class CriarPedidoReservaSAPScheduler implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {
    global void execute(SchedulableContext sc) {
        Database.executeBatch(this, 1);
    }

    global List<Resgate__c> start(Database.BatchableContext bc) {
        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasParaVerificarAsReservas();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);

        List<Resgate__c> resgates = new ResgateRepository().obterResgateDeReservasMontreal(dataDeValidacao);
        System.debug('Quantidade de Resgates que serão integrados no SAP pelo JOB: ' + resgates.size());
        return resgates;
    }

    global void execute(Database.BatchableContext bc, List<Resgate__c> scope) {
        try {
            if (!scope.isEmpty()) new GerarPedidoReservaSAPUseCase(scope).executar();
        } catch(Exception ex) {
            new Log().excecao(ex);
        }
    }

    global void finish(Database.BatchableContext bc) {
        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasParaVerificarAsReservas();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);

        List<Resgate__c> resgates = new ResgateRepository().obterResgateDeReservasMontreal(dataDeValidacao);
        if (!resgates.isEmpty() && !Test.isRunningTest()) {
            System.scheduleBatch(new CriarPedidoReservaSAPScheduler(), 'Job Criar Pedido Reserva SAP', 0, 1);
        }
     }
}