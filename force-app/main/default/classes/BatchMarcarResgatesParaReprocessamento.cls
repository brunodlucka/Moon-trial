public with sharing class BatchMarcarResgatesParaReprocessamento implements Database.Batchable<sObject>, Database.AllowsCallouts {

    private String query;

    public BatchMarcarResgatesParaReprocessamento(String query) {
        this.query = query;
    }

    public BatchMarcarResgatesParaReprocessamento() {}

    public Database.QueryLocator start(Database.BatchableContext bc) {

        if (query == null) {
            query = 'SELECT IdVindiComplemento__c, Conta__r.Name FROM Resgate__c WHERE IdVindiComplemento__c <> null AND ComplementoCanceladoVindi__c <> true AND CreatedDate >= 2025-12-01T00:00:00.000-03:00';
        }

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Resgate__c> resgates) {

        ProdutoAssinaturaVindiCallout produtoCallout = new ProdutoAssinaturaVindiCallout();
        ProdutoAssinaturaVindiCallout.ProductItemResponse produtoResponse = new ProdutoAssinaturaVindiCallout.ProductItemResponse();

        for (Resgate__c resgate : resgates) {
            produtoResponse = produtoCallout.obterPorItemDaAssinatura(resgate.IdVindiComplemento__c);

            if (produtoResponse.product_item.uses > 0) {
                continue;
            }

            resgate.Reprocessamento__c = true;
        }

        update resgates;
    }

    public void finish(Database.BatchableContext bc) {}

}