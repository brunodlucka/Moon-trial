public class TokenSAP extends BaseCallOut {
    Log log;
    private String cookie;

    public TokenSAP (Log log) {
        this.log = log;
    }

    public String obter() {

        if(possuiAutenticacaoValida()) {
            System.debug('usou token guardado');
         	return cookie;   
        }
       
        System.debug('chamou api');

        Request requisicao = new Request();
        requisicao.montarCorpo();
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('LoginSAP')
            .setBody((JSON.serialize(requisicao)))
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_LOGIN_SAP);

        Response res = (Response) JSON.deserialize(response.getBody(), Response.class);
        cookie = res.getCookie();
        return cookie;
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

        public String getCookie() {
            return string.format('B1SESSION={0}; CompanyDB=SBOMONTREAL; ROUTEID=.node4', new string[]{SessionId});
        }
    }
}