global class BatchCarregarIMProdutoRESAP implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 100);
    }

    public List<ProdutoAssinaturaVindiBO__b> start(Database.BatchableContext bc) {
        return !Test.isRunningTest() ? obterIMsProdutoParaCarregar() : new List<ProdutoAssinaturaVindiBO__b> { gerarItemMigracaoTest() };
    }

    public void execute(Database.BatchableContext bc, List<ProdutoAssinaturaVindiBO__b> produtosBO) {
        try {
            new CarregarIMProdutoMigracaoRESAP(produtosBO).executar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { 
        List<ProdutoAssinaturaVindiBO__b> itensBO = obterIMsProdutoParaCarregar();
        if (!itensBO.isEmpty()) System.scheduleBatch(new BatchCarregarIMProdutoRESAP(), 'Job Carregar IMs de produto RESAP', 1, 100);
    }

    @TestVisible
    public ProdutoAssinaturaVindiBO__b gerarItemMigracaoTest() {
        ProdutoAssinaturaVindiBO__b itemBO = new ProdutoAssinaturaVindiBO__b(
            ProcessadoNoSF__c = 'FALSE',
            ProductItemId__c = '234234'
        );
        return itemBO;
    }

    private List<ProdutoAssinaturaVindiBO__b> obterIMsProdutoParaCarregar() {
        return [SELECT 
                    ProcessadoNoSF__c,
                    ProductItemId__c,
                    DataCriacao__c,
                    ValorUnitario__c,
                    Quantidade__c,
                    ItemDeManutencao__c,
                    ValorEmAberto__c,
                    ValorPago__c,
                    CiclosPagos__c,
                    CiclosUtilizados__c,
                    CiclosTotais__c,
                    ClienteId__c,
                    AssinaturaId__c,
                    AssinaturaId__r.SBQQ__OriginalQuoteLine__c,
                    ProductName__c
                FROM ProdutoAssinaturaVindiBO__b 
                WHERE ProcessadoNoSF__c = 'FALSE' 
                LIMIT 1000];
    }
}