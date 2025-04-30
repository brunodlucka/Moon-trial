global class BatchCarregarIMDescontoRESAP implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 100);
    }

    public List<DescontoProdutoAssinaturaVindiBO__b> start(Database.BatchableContext bc) {
        return !Test.isRunningTest() ? obterIMsDescontoParaCarregar() : new List<DescontoProdutoAssinaturaVindiBO__b> { gerarItemMigracaoTest() };
    }

    public void execute(Database.BatchableContext bc, List<DescontoProdutoAssinaturaVindiBO__b> descontosBO) {
        try {
            new CarregarIMDescontoMigracaoRESAP(descontosBO).executar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { 
        List<DescontoProdutoAssinaturaVindiBO__b> itensBO = obterIMsDescontoParaCarregar();
        if (!itensBO.isEmpty()) System.scheduleBatch(new BatchCarregarIMDescontoRESAP(), 'Job Carregar IMs de desconto RESAP', 1, 100);
    }

    @TestVisible
    public DescontoProdutoAssinaturaVindiBO__b gerarItemMigracaoTest() {
        DescontoProdutoAssinaturaVindiBO__b itemBO = new DescontoProdutoAssinaturaVindiBO__b(
            ProcessadoNoSF__c = 'FALSE',
            DiscountId__c = '123123',
            ProductItemId__c = '234234'
        );
        return itemBO;
    }

    private List<DescontoProdutoAssinaturaVindiBO__b> obterIMsDescontoParaCarregar() {
        return [SELECT 
                    ProcessadoNoSF__c,
                    DiscountId__c,
                    ProductItemId__c,
                    DataCriacao__c,
                    ValorMonetario__c,
                    ValorPercentual__c,
                    CiclosUtilizados__c,
                    CiclosTotais__c,
                    ClienteId__c,
                    AssinaturaId__c,
                    AssinaturaId__r.SBQQ__OriginalQuoteLine__c
                FROM DescontoProdutoAssinaturaVindiBO__b 
                WHERE ProcessadoNoSF__c = 'FALSE' 
                LIMIT 1000];
    }
}