public class ClearSaleBiometriaCacheTokenManager {
    public static final String CACHE_KEY = 'apiTokenBio';
    public static final String CACHE_PARTITION = 'local.DefaultPartition';

    public static void storeToken(String token, Datetime expiryDate) {
        Cache.OrgPartition cache = Cache.Org.getPartition(CACHE_PARTITION);
        cache.put(CACHE_KEY, token);
        cache.put(CACHE_KEY + 'Expiry', expiryDate);
    }

    public static String getValidToken() {
        
        Cache.OrgPartition cache = Cache.Org.getPartition(CACHE_PARTITION);
        String token = (String) cache.get(CACHE_KEY);
        Datetime expiryDate = (Datetime) cache.get(CACHE_KEY + 'Expiry');

        if (token != null && expiryDate != null && expiryDate > Datetime.now()) {
            return token;
        }else {
            Resposta dadosToken = obterToken();

            Datetime dataLimite = Datetime.now().addSeconds(dadosToken.expiresInSeconds - 1000); // - 1000 para não correr o risco do token expirar durante o processamento do batch!

            storeToken(dadosToken.token, dataLimite);

            return dadosToken.token;
        }
    }

    private static Resposta obterToken () {        
        CorpoDaRequisicaoAutenticacao corpo = new CorpoDaRequisicaoAutenticacao();
        corpo.montarCorpo();
        
        HttpRestBuilder montador = new HttpRestBuilder();

        Map<String,String> cabecalhos = new Map<String, String> {
            'Content-Type' => 'application/json'
        };
        
        montador.setCustomSettings('PostAuthClearSaleBiometriaAPI')
                .setHeader(cabecalhos)
                .setBody(corpo.converterParaJSON());

        HttpResponse response = montador.send();
        Resposta respostaToken = (Resposta)JSON.deserialize(response.getBody(), Resposta.class);
        
    	return respostaToken;
    }

    public class CorpoDaRequisicaoAutenticacao {

        public String UserName { get; set; }
        public String Password { get; set; }
        
        public String converterParaJSON () {
            return JSON.serialize(this);
        }

        public void montarCorpo() {            
            this.UserName = Request_Parameters__c.getInstance('PostAuthClearSaleBiometriaAPI')?.Username__c;
            this.Password = Request_Parameters__c.getInstance('PostAuthClearSaleBiometriaAPI')?.Password__c;
        }
    }

    public class Resposta {
        public String token { get; set; }
        public Integer expiresInSeconds { get; set; }
    }
}