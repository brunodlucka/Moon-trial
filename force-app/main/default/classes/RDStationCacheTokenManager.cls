public class RDStationCacheTokenManager {

    public static final String CACHE_KEY = 'apiTokenRDStation';

    public static String getValidToken() {
        
        String token = CacheTokenController.obterDoCache(CACHE_KEY);

        if (token != null) {
            return token;
        } else {
            Resposta dadosToken = obterToken();

            Datetime dataLimite = Datetime.now().addSeconds(dadosToken.expires_in - 1000);

            CacheTokenController.armazenarToken(dadosToken.access_token, dataLimite);

            return dadosToken.access_token;
        }
    }

    private static Resposta obterToken () {

        CorpoDaRequisicaoAutenticacao corpo = new CorpoDaRequisicaoAutenticacao();
        corpo.montarCorpo();

        HttpRestBuilder montador = new HttpRestBuilder();

        Map<String,String> headers = new Map<String, String> {
            'Content-Type' => 'application/json',
            'User-Agent' => 'SalesforceApexClient'
        };        

        montador.setCustomSettings('ObterTokenRDStation')
        .setHeader(headers)
        .setBody(corpo.converterParaJSON());

        HttpRequest request = montador.getHttpRequest();

        HttpResponse resposta = montador.send();
        Resposta respostaToken = (Resposta)JSON.deserialize(resposta.getBody(), Resposta.class);
        
    	return respostaToken;
    }

    public class CorpoDaRequisicaoAutenticacao {

        public String client_id { get; set; }
        public String client_secret { get; set; }
        public String refresh_token { get; set; }
        
        public String converterParaJSON () {
            return JSON.serialize(this);
        }

        public void montarCorpo() {            
            this.client_id = Request_Parameters__c.getInstance('ObterTokenRDStation')?.Client_ID__c;
            this.client_secret = Request_Parameters__c.getInstance('ObterTokenRDStation')?.Client_Secret__c;
            this.refresh_token = Request_Parameters__c.getInstance('ObterTokenRDStation')?.Refresh_Token__c;
        }
    }

    public class Resposta {
        public String access_token { get; set; }
        public Integer expires_in { get; set; }
    }
}