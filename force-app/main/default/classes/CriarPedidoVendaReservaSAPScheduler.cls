global class CriarPedidoVendaReservaSAPScheduler implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {

    List<Resgate__c> resgates = new List<Resgate__c>();
    List<Asset> ativos = new List<Asset>();
    ResgateRepository resgateRepo = new ResgateRepository();
    AssetRepository ativoRepo = new AssetRepository();

    Set<String> setResgates = new Set<String>();

    global void execute(SchedulableContext sc) {
        System.debug('SchedulableContext ');
        Database.executeBatch(this,20);
    }

    public List<Resgate__c> start(Database.BatchableContext bc) {
        System.debug('BatchableContext ');

        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasParaVerificarAsReservas();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);
        ativos = ativoRepo.obterResgatesParaGerarPedidoDeVenda(dataDeValidacao);

        for (Asset ativo : ativos) {
            setResgates.add(ativo.Resgate__r.Name);
        }

        resgates = resgateRepo.obterResgateDeReservasMontrealParaGerarPedidoDeVenda(setResgates);

        System.debug('diasArmazenamento ' + diasArmazenamento);
        System.debug('dataDeValidacao ' + dataDeValidacao);
        System.debug('resgates para gerar pedido de venda ' + resgates.size());

        return resgates;
    }

    public void execute(Database.BatchableContext bc, List<Resgate__c> scope) {
        try {
            System.debug('scope ' + scope);
            new GerarPedidoVendaReservaSAPUseCase(scope).executar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { }
}