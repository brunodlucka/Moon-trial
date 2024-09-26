/**
 * Batch para previsibilizar as assinaturas com seus respectivos de para de quantidade e valores, referente a migração de planos.
 * Autor: Leonardo Barão
 * Data: 11/09/2024
 */
global class BatchPreviewMigracaoPlano implements Database.Batchable<SObject>, Database.AllowsCallouts {
    public List<SBQQ__Subscription__c> start(Database.BatchableContext bc) {
        return [SELECT Id,
                        Name,
                        SBQQ__Product__c,
                        SBQQ__Quantity__c,
                        DiariasNaoUtilizadas__c,
                        SBQQ__SubscriptionType__c,
                        SBQQ__ProductSubscriptionType__c,
                        SBQQ__RenewalQuantity__c,
                        SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                        SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c,
                        (
                            SELECT Id, Status, Resgate__c, Valor_de_resgate__c
                            FROM SBQQ__CoveredAssets__r
                            WHERE Status IN ('Reservado', 'Em conversão')
                        )
                FROM SBQQ__Subscription__c
                WHERE Status__c = 'Ativo'
                AND SBQQ__Contract__r.Status = 'Draft'
                AND 
                (
                    SBQQ__Product__r.ProductCode LIKE 'BASICO%'
                    OR
                    SBQQ__Product__r.ProductCode LIKE 'EXCLUSIVO%'
                    OR
                    SBQQ__Product__r.ProductCode LIKE 'PLUS%'
                )
                AND SBQQ__Account__r.Type = 'Cliente' 
                AND SBQQ__Quantity__c > 0
                AND
                (
					SBQQ__EndDate__c >= TODAY
					OR
					(SBQQ__RenewedDate__c != null AND SBQQ__EndDate__c >= LAST_N_MONTHS:15)
                )];
    }

    public void execute(Database.BatchableContext bc, List<SBQQ__Subscription__c> scope) {
        try {
            if (!scope.isEmpty()) {
                SBQQ__Subscription__c sub = scope[0];

                System.debug('Iniciando preenchimento preview -> ' + sub.Name);
                new PopularPreviewMigracaoPlano(sub).executar();
                System.debug('Finalizando preenchimento preview -> ' + sub.Name);
            }
        } catch(Exception ex) {
            System.debug('Exception Message -> ' + ex.getMessage());
            System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
            new Log().excecao(ex);
        }
    }

    public void finish(Database.BatchableContext bc) { }
}