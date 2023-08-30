/**
 * Controller utilizada para retornar os nomes distintos das assinaturas que possuem diárias reservadas. 
 * Utilizado pelo flow (Caso - Cancelamento de assinaturas).
 * Finalidade: Se essa lista retornada possuir alguma assinatura, impede o cancelamento de seguir. 
 *             Exibe o nome das assinaturas na tela de mensagem de erro.
 * Autor: Leonardo Barão
 * Data: 29/08/2023
 */
global without sharing class ObterNomesAssinaturasController {

    @InvocableMethod
    public static List<List<String>> executar(List<List<SBQQ__Subscription__c>> subscriptions) {
        List<List<String>> listFinalAssinaturaNomes = new List<List<String>>();
        List<String> listAssinaturaNomes = new List<String>();

        Set<Id> assinaturaIds = new Set<Id>();

        for (List<SBQQ__Subscription__c> subs : subscriptions) {
            for (SBQQ__Subscription__c sub : subs) {                   
                assinaturaIds.add(sub.Id);                    
            }
        }

        try {
            SubscriptionRepository subRepo = new SubscriptionRepository();
            List<SBQQ__Subscription__c> assinaturas = subRepo.obterAssinaturasComDiariasReservadas(assinaturaIds);
            for (SBQQ__Subscription__c assinatura : assinaturas) {
                Integer diariasReservadas = assinatura.SBQQ__CoveredAssets__r?.size();
                if (diariasReservadas != null && diariasReservadas > 0) {
                    listAssinaturaNomes.add(assinatura.Name);
                }
            }
        } catch (Exception ex) {
            new Log().excecao(ex);
        }

        listFinalAssinaturaNomes.add(listAssinaturaNomes);
        return listFinalAssinaturaNomes;
    }
}