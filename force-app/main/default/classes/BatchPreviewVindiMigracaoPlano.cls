/**
 * Batch para previsibilizar as assinaturas com seus respectivos valores e descontos na Vindi, utilizado pela migração de planos.
 * Autor: Leonardo Barão
 * Data: 12/09/2024
 */
global class BatchPreviewVindiMigracaoPlano implements Database.Batchable<SObject>, Database.AllowsCallouts {
    public List<SBQQ__Subscription__c> start(Database.BatchableContext bc) {
        return obterSubsParaProcessamento();
    }

    public void execute(Database.BatchableContext bc, List<SBQQ__Subscription__c> scope) {
        if (!scope.isEmpty()) {
            SBQQ__Subscription__c sub = scope[0];
            try {
                System.debug('Iniciando preenchimento preview Vindi -> ' + sub.Name);
                Id assinaturaId = sub.Id;
                String productItemIdOriginal = sub.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c;
                String productItemIdCorrente = sub.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
                new PopularPreviewVindiMigracaoPlano.PreviewVindiMigracaoPlano(assinaturaId, productItemIdOriginal, productItemIdCorrente).executar();
                System.debug('Finalizando preenchimento preview Vindi -> ' + sub.Name);
            } catch(Exception ex) {
                System.debug('Exception -> ' + sub.Name);
                System.debug('Exception Message -> ' + ex.getMessage());
                System.debug('Exception StackTrace -> ' + ex.getStackTraceString());
                new Log().excecao(ex);
            }
        }
    }

    public void finish(Database.BatchableContext bc) { 
        List<SBQQ__Subscription__c> subsParaProcessamento = obterSubsParaProcessamento();

        if (!subsParaProcessamento.isEmpty()) {
            if (!Test.isRunningTest()) System.scheduleBatch(new BatchPreviewVindiMigracaoPlano(), 'Job Migracao Planos Vindi - Dinamico', 1, 1);
        }
    }

    private List<SBQQ__Subscription__c> obterSubsParaProcessamento() {
        /** obter as assinaturas que estão no PreviewVindi */
        Set<Id> subsIds = new Set<Id>();
        List<MigracaoPlanoVindi__b> subsPreviewVindi = [SELECT Assinatura__c FROM MigracaoPlanoVindi__b];
        for (MigracaoPlanoVindi__b itemPreview : subsPreviewVindi) {
            subsIds.add(itemPreview.Assinatura__c);
        }

        return [SELECT Id,
                        Name,
                        SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
                        SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c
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
                AND (SBQQ__QuoteLine__r.IdVindiItemAssinatura__c != null OR SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c != null)
                AND Id NOT IN: subsIds
                AND
                (
					SBQQ__EndDate__c >= TODAY
					OR
					(SBQQ__RenewedDate__c != null AND SBQQ__EndDate__c >= LAST_N_MONTHS:15)
                )                
                LIMIT 20];
    }
}