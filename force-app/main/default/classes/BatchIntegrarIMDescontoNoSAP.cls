//Teste: IntegrarIMDescontoNoSAPTest
global class BatchIntegrarIMDescontoNoSAP implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 100);
    }

    public List<Item_de_manutencao__c> start(Database.BatchableContext bc) {
        return obterIMsParaIntegrar();
    }

    public void execute(Database.BatchableContext bc, List<Item_de_manutencao__c> itens) {
        try {
            new IntegrarIMDescontoNoSAP(itens).executar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { 
        List<Item_de_manutencao__c> itens = obterIMsParaIntegrar();
        if (!itens.isEmpty() && !Test.isRunningTest()) System.scheduleBatch(new BatchIntegrarIMDescontoNoSAP(), 'Job Carregar IMs de desconto de retenção no SAP', 1, 100);
    }

    private List<Item_de_manutencao__c> obterIMsParaIntegrar() {
        Set<Id> tipos = new Set<Id> {
            ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO
        };

        return [SELECT 
                    Id,
                    Name,
                    DataCriacaoVindi__c,
                    Conta__c,
                    Assunto__r.Name,
                    Assinatura__r.Name,
                    Assinatura__r.SBQQ__OriginalQuoteLine__r.DocEntry__c,
                    Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c,
                    Assinatura__r.SBQQ__Account__r.Id_SAP_txt__c,
                    Assinatura__r.SBQQ__Account__r.Id_SAP__c,
                    Assinatura__r.SBQQ__Contract__r.EndDate,
                    RecordTypeId,
                    CiclosTotais__c,
                    Valor__c,
                    ValorTotal__c,
                    DocEntry__c,
                    DocNum__c,
                    TransNum__c
                FROM Item_de_manutencao__c 
                WHERE RecordTypeId IN: tipos
                AND DocEntry__c = null
                AND Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c != null
                AND ValorPercentual__c < 100
                ORDER BY DataCriacaoVindi__c
                LIMIT 1000];
    }
}