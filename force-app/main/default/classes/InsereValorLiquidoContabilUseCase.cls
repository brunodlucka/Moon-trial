public class InsereValorLiquidoContabilUseCase {

    private List<SBQQ__Subscription__c> newRecordList;

    public InsereValorLiquidoContabilUseCase(List<SBQQ__Subscription__c> newRecordList) {
        this.newRecordList = newRecordList;
    }

    public void executar() {

        try{
            List<Subscription_Integration_Event__e> events = new List<Subscription_Integration_Event__e>();
            for(SBQQ__Subscription__c subscription : newRecordList){
                events.add(new Subscription_Integration_Event__e(SubscriptionId__c = subscription.Id));
            }
            
            EventBus.publish(events);
            
        }catch(Exception ex) {
            new Log().excecao(ex);
        }

    }

    @future(callout=true)
    public static void atualizarSubscription(String subscriptionId) {
        try{
            SubscriptionRepository assinaturaRepo = new SubscriptionRepository();
            SBQQ__Subscription__c subscription = assinaturaRepo.obterPorId(subscriptionId);
            subscription.Valor_liquido_contabil__c = subscription.Valor_Total_Liquido_da_Assinatura__c;

            assinaturaRepo.atualizar(subscription);
        }catch(Exception e){
            new Log().excecao(e);
        }
    }

}