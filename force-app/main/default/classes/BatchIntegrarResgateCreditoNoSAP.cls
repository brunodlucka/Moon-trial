//IntegrarResgateCreditoNoSAPTest
global class BatchIntegrarResgateCreditoNoSAP implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 100);
    }

    public List<Resgate_de_Credito__c> start(Database.BatchableContext bc) {
        return obterResgatesDeCreditoParaIntegrar();
    }

    public void execute(Database.BatchableContext bc, List<Resgate_de_Credito__c> resgatesCred) {
        try {
            new IntegrarResgateCreditoNoSAP(resgatesCred).executar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { 
        List<Resgate_de_Credito__c> resgatesCred = obterResgatesDeCreditoParaIntegrar();
        if (!resgatesCred.isEmpty() && !Test.isRunningTest()) System.scheduleBatch(new BatchIntegrarResgateCreditoNoSAP(), 'Job reconciliar resgates de crédito no SAP', 1, 100);
    }

    private List<Resgate_de_Credito__c> obterResgatesDeCreditoParaIntegrar() {
        Set<Id> tipos = new Set<Id> {
            ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE,
            ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL,
            ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_NOVO,
            ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA
        };

        return [SELECT 
                    Id,
                    CreatedDate,
                    Valor_resgatado__c,
                    ReconNum__c,
                    Conta__c,
                    Conta__r.Id_SAP__c,
                    Conta__r.Id_SAP_txt__c,
                    ItemDeManutencao__r.DocEntry__c,
                    ItemDeManutencao__r.TransNum__c,
                    QuoteLine__r.DocEntry__c,
                    QuoteLine__r.TransNum__c,
                    Carta_de_credito__r.DocEntry_SAP__c,
                    Carta_de_credito__r.TransNum_SAP__c,
                    ItemDeManutencaoAbatimento__r.DataCriacaoVindi__c,
                    ItemDeManutencaoAbatimento__r.CiclosTotais__c
                FROM Resgate_de_Credito__c 
                WHERE RecordTypeId IN: tipos 
                AND ReconNum__c = null
                AND ItemDeManutencaoAbatimento__c != null
                AND Carta_de_credito__r.DocEntry_SAP__c != null
                AND Carta_de_credito__r.TransNum_SAP__c != null
                AND (ItemDeManutencao__r.DocEntry__c != null OR QuoteLine__r.DocEntry__c != null)
                AND (ItemDeManutencao__r.TransNum__c != null OR QuoteLine__r.TransNum__c != null)
                LIMIT 1000];
    }
}