public class ClearSaleBiometriaCacheTokenManager {
    public static final String CACHE_KEY = 'apiTokenBio';
<<<<<<< HEAD
=======
    Log log;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

    public static String getValidToken(Log log) {

        try {
        
            String token = CacheTokenController.obterDoCache(CACHE_KEY);

            if (token != null) {
                if (log != null) log.logBiometria('Token recuperado com sucesso: ' + token);
                return token;
            } else {
                Resposta dadosToken = obterToken();

                Datetime dataLimite = Datetime.now().addSeconds(dadosToken.expiresInSeconds - 1000); // - 1000 para não correr o risco do token expirar durante o processamento do batch!

                CacheTokenController.armazenarToken(dadosToken.token, dataLimite);

                if (log != null) log.logBiometria('Token requisitado: ' + dadosToken);

                return dadosToken.token;
            }
        } catch (Exception e) {
            if (log != null) log.excecaoSemSalvar(e);
            return null;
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