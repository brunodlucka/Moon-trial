public class CacheTokenController {
    private static final String CACHE_PARTITION = 'local.DefaultPartition';
    public static String CACHE_KEY;

    public static void armazenarToken(String token, Datetime expiryDate) {
        Cache.OrgPartition cache = Cache.Org.getPartition(CACHE_PARTITION);
        cache.put(CACHE_KEY, token);
        cache.put(CACHE_KEY + 'Expiry', expiryDate);
    }

    public static String obterDoCache(String chave){
        CACHE_KEY = chave;
        if(CACHE_KEY == null) return null;

        Cache.OrgPartition cache = Cache.Org.getPartition(CACHE_PARTITION);
        String token = (String) cache.get(CACHE_KEY);
        Datetime expiryDate = (Datetime) cache.get(CACHE_KEY + 'Expiry');

        System.debug('expiryDate --> '  + expiryDate);
        System.debug('Datetime.now() --> '  + Datetime.now());

        if (token != null && expiryDate != null && expiryDate > Datetime.now()) {
            return token;
        }
        return null;
    }
}