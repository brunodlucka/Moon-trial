public without sharing class QueryParametrizadaController {
    @AuraEnabled
    public static Integer getCount(String query){
        return Database.countQuery(query);
    }

    @AuraEnabled
    public static Decimal getSum(String query){
        AggregateResult[] results = Database.Query(query);
        Decimal result = (Decimal)results[0].get('expr0');

        if(result != null)
            return result;
        else
            return 0;
    }

    @AuraEnabled
    public static string getAccountidCommunity(){
        return new UserRepository().obterUsuarioLogado().AccountId;
    }

    @AuraEnabled
    public static Date getDate(String query){
        List<SObject> objs = Database.query(query);
        SObject obj = objs[0];
        if(obj instanceOf Asset){
            return ((Asset)obj).Data_Validade_Fim__c;
        }
        return null;
    }

    @AuraEnabled(cacheable=true)
    public static List<SBQQ__Subscription__c> getSubscriptions(){
        String accountId = new UserRepository().obterUsuarioLogado().AccountId;
        return new SubscriptionRepository().obterPor(accountId);
    }
}