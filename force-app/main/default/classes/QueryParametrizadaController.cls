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

    @AuraEnabled(cacheable=true)
    public static List<SBQQ__Subscription__c> obterFonteDeDadosDaTabelaDeAssinaturasLWC(){
        UserRepository userRepo = new UserRepository();
        SubscriptionRepository subRepo = new SubscriptionRepository();

        String idConta = userRepo.obterUsuarioLogado().AccountId;

        Map<Id, SBQQ__Subscription__c> mapAssinaturas = new Map<Id, SBQQ__Subscription__c> (subRepo.obterAssinaturasVigentesPorConta(idConta));
        
        Map<Id, SBQQ__Subscription__c> mapAssinaturasProrrogadas = new Map<Id, SBQQ__Subscription__c> (subRepo.obterIdsAssinaturasProrrogadasPorConta(idConta));
        Set<Id> assinaturasIds = new Set<Id>();
        for (SBQQ__Subscription__c assinaturaProrrogada : mapAssinaturasProrrogadas.values()) {
            assinaturasIds.add(assinaturaProrrogada.SBQQ__OriginalQuoteLine__r.SBQQ__RenewedSubscription__c);
        }

        Map<Id, SBQQ__Subscription__c> mapAssinaturasProrrogadasEnriquecidas = new Map<Id, SBQQ__Subscription__c> (subRepo.obterAssinaturasComDiariasVigentes(assinaturasIds));
        for (SBQQ__Subscription__c assinaturaProrrogada : mapAssinaturasProrrogadasEnriquecidas.values()) {
            Integer ativosAssinatura = assinaturaProrrogada.SBQQ__CoveredAssets__r?.size();
            if (ativosAssinatura != null && ativosAssinatura > 0 && !mapAssinaturas.containsKey(assinaturaProrrogada.Id)) {
                mapAssinaturas.put(assinaturaProrrogada.Id, assinaturaProrrogada);
            }
        }

        return mapAssinaturas.values();
    } 
}