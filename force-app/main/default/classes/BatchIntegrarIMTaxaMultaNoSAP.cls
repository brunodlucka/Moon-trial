global class BatchIntegrarIMTaxaMultaNoSAP implements Schedulable, Database.Batchable<SObject>, Database.AllowsCallouts {
    public void execute(SchedulableContext ctx) {
        Database.executeBatch(this, 100);
    }

    public List<Item_de_manutencao__c> start(Database.BatchableContext bc) {
        return obterIMsParaIntegrar();
    }

    public void execute(Database.BatchableContext bc, List<Item_de_manutencao__c> itens) {
        try {
            new IntegrarIMTaxaMultaNoSAP(itens).executar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { 
        //List<Item_de_manutencao__c> itens = obterIMsParaIntegrar();
        //if (!itens.isEmpty()) System.scheduleBatch(new BatchIntegrarIMTaxaMultaNoSAP(), 'Job Carregar IMs de taxa e multa no SAP', 1, 100);
    }

    private List<Item_de_manutencao__c> obterIMsParaIntegrar() {
        Set<Id> tipos = new Set<Id> {
            ItemDeManutencaoTipoDeRegistro.TAXA_DE_PRORROGACAO
        };

        if(Test.isRunningTest()) tipos.add(ItemDeManutencaoTipoDeRegistro.MULTA_NAO_COMPENSATORIA);

        return [SELECT 
                    Id,
                    Name,
                    DataCriacaoVindi__c,
                    Conta__c,
                    Assunto__r.Name,
                    Assinatura__r.Name,
                    Assinatura__r.SBQQ__SubscriptionStartDate__c,
                    Assinatura__r.SBQQ__EndDate__c,
                    Assinatura__r.SBQQ__Account__r.Id_Assinatura_Vindi__c,
                    Assinatura__r.SBQQ__Account__r.Id_SAP_txt__c,
                    Assinatura__r.SBQQ__Account__r.Id_SAP__c,
                    Assinatura__r.SBQQ__Contract__r.Data_do_ultimo_vencimento__c,
                    Assinatura__r.SBQQ__Contract__r.ContractNumber,
                    Assinatura__r.SBQQ__Contract__r.ID_Assinatura_SAP__c,
                    Assinatura__r.SBQQ__Contract__r.StartDate,
                    Assinatura__r.SBQQ__Contract__r.EndDate,
                    Assinatura__r.SBQQ__Product__r.Categoria_SAP__c,
                    Assinatura__r.SBQQ__Product__r.Control_Account__c,
                    Caso__r.CreatedDate,
                    Caso__r.Quant_de_meses_prorrogados__c,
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
                AND Assinatura__c != null
                AND ValorEmAberto__c > 0
                AND ValorTotal__c > 0
                ORDER BY DataCriacaoVindi__c
                LIMIT 1000];
    }
}