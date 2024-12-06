public class TokenSAP extends BaseCallOut {
    Log log;
    private String cookie;
    public static final String CACHE_KEY = 'apiTokenSAP';

    public TokenSAP (Log log) {
        this.log = log;
    }

    public String obter() {

        if(possuiAutenticacaoValida()) {
            System.debug('usou token guardado');
         	return cookie;   
        }

        cookie = CacheTokenController.obterDoCache(CACHE_KEY);

        if(possuiAutenticacaoValida()){
            System.debug('usou token  em cache de plataforma');
            System.debug('cookie --> ' + cookie);
            return cookie;
        }
       
        Response res = (Response) JSON.deserialize(obterCookieViaAPI(), Response.class);
        cookie = res.getCookie();

        Datetime dataLimite = Datetime.now().addMinutes(res.SessionTimeout - 1);

        System.debug('dataLimite --> ' + dataLimite);

        CacheTokenController.armazenarToken(cookie, dataLimite);

        return cookie;
    }

    private String obterCookieViaAPI(){

        Request requisicao = new Request();
        requisicao.montarCorpo();
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('LoginSAP')
            .setBody((JSON.serialize(requisicao)))
            .send();

        System.debug('response.getBody() --> ' + response.getBody());
        
        System.debug('chamou api');

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_LOGIN_SAP);

        return response.getBody();
    }

    public void salvarLogs() {
        this.log.salvar();
    }

    private Boolean possuiAutenticacaoValida() {
        return String.isNotBlank(cookie);
    }

    public class Request {
        public String CompanyDB { get; set; }
        public String UserName { get; set; }
        public String Password { get; set; }

        public void montarCorpo() {
            this.CompanyDB = Request_Parameters__c.getInstance('LoginSAP')?.Company_DB_Login_SAP__c;
            this.UserName = Request_Parameters__c.getInstance('LoginSAP')?.UserName_Login_SAP__c;
            this.Password = Request_Parameters__c.getInstance('LoginSAP')?.Password_Login_SAP__c;
        }
    }

    public class Response {
        public String SessionId { get; set; }
        public Integer SessionTimeout { get; set; }

        public String getCookie() {
            return string.format('B1SESSION={0}; CompanyDB=SBOMONTREAL; ROUTEID=.node4', new string[]{SessionId});
        }
    }
}