global without sharing class ObterAssinaturaIdsVindiController {
    public static final Integer TOTAL_CICLOS_PADRAO = 12;

    @InvocableMethod
    public static List<List<String>> executar(List<List<SBQQ__Subscription__c>> subscriptions) {
        List<List<String>> listFinalAssinaturaIds = new List<List<String>>();
        List<String> listAssinaturaIds = new List<String>();

        try {
            SubscriptionRepository subRepo = new SubscriptionRepository();
            AssinaturaVindiCallout assinaturaCallout = new AssinaturaVindiCallout();
            Set<Id> assinaturaIds = new Set<Id>();

            for (List<SBQQ__Subscription__c> subs : subscriptions) {
                for (SBQQ__Subscription__c sub : subs) {                   
                    assinaturaIds.add(sub.Id);                    
                }
            }

            List<SBQQ__Subscription__c> assinaturas = subRepo.obterPorId(assinaturaIds);
            AssinaturaVindiCallout.SubscriptionResponse response = assinaturaCallout.obterAssinatura(assinaturas[0].SBQQ__Account__r.Id_Assinatura_Vindi__c);

            for (SBQQ__Subscription__c assinatura : assinaturas) {
                String produtoVindiId = assinatura.SBQQ__OriginalQuoteLine__r.IdVindiItemAssinatura__c;

                if(String.isNotEmpty(produtoVindiId)){
                    AssinaturaVindiCallout.ProductItem productItem = response.subscription.obterProductItem(produtoVindiId);

                    Integer cycles = isAssinaturaLegada(assinatura) ? TOTAL_CICLOS_PADRAO : productItem.cycles;
                    Integer uses = productItem.uses;

                    if (cycles != uses) {
                        listAssinaturaIds.add(assinatura.Id);
                    }
                }                 
            }

            assinaturaCallout.salvarLogs(null);
        } catch (Exception e) {
            new Log().excecao(e);
        }
        
        listFinalAssinaturaIds.add(listAssinaturaIds);
        return listFinalAssinaturaIds;
    }

    private static Boolean isAssinaturaLegada(SBQQ__Subscription__c assinatura) {
        return assinatura.SBQQ__OriginalQuoteLine__r?.Ciclos_totais_Legado__c != null;
    }
}