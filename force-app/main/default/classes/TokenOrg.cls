public class TokenOrg {
    private static final String ACCESS_TOKEN = 'access_token';
    private static final String USERNAME = 'username';
    private static final String CLIENT_SECRET = 'client_secret';
    private static final String CLIENT_ID = 'client_id';
    private static final String PASSWORD = 'password';
    private static final String GRANT_TYPE = 'grant_type';
    private static final String EXPIRES = 'exp';

    Request_Parameters__c  params;
    Log log;

    public TokenOrg(Log log) {
        this.log = log;
    }

    public TokenOrg(String requestParameterName, Log log) {
        this.params = Request_Parameters__c.getValues(requestParameterName);
        this.log = log;
    }

    public void setParams(String requestParameterName) {
        this.params = Request_Parameters__c.getValues(requestParameterName);
    }

    public String obter() {
        Map<String,String> paramsUrl = new Map<String,String>();
        paramsUrl.put(GRANT_TYPE, PASSWORD);
        paramsUrl.put(CLIENT_ID, params.Client_ID__c);
        paramsUrl.put(CLIENT_SECRET, params.Client_Secret__c);
        paramsUrl.put(USERNAME, params.Username__c);
        paramsUrl.put(PASSWORD, params.Password__c);

        HttpResponse response = new HttpRestBuilder()
            .setEndpoint(params.EndPoint__c)
            .setMethod(params.Method__c)
            .setParams(paramsUrl)
            .send();

        Map<String,Object> tokenMap = (Map<String,Object>) JSON.deserializeUntyped(response.getBody());
        String token = (String) tokenMap.get(ACCESS_TOKEN);
        this.log.add(LogTipo.OBTER_TOKEN_AUTENTICACAO, '', response.getStatusCode() == 200 ? 'Token obtido com sucesso!' : response.getBody());
        return token;
    }

    public ResponseToken introspect(String token) {
        String payload = 'token={0}&client_id={1}&client_secret={2}';
        String body = String.format(payload, new List<String> {
            token, params.Client_ID__c, params.Client_Secret__c
        });

        Map<String, String> headers = new Map<String, String>();
        headers.put('Content-Type', 'application/x-www-form-urlencoded');

        HttpResponse response = new HttpRestBuilder()
            .setEndpoint(params.EndPoint__c)
            .setMethod(params.Method__c)
            .setHeader(headers)
            .setBody(body)
            .send();        

        this.log.add(LogTipo.OBTER_TOKEN_AUTENTICACAO, '', response.getStatusCode() == 200 ? 'Token validado com sucesso!' : response.getBody());            
        
        Map<String,Object> tokenMap = (Map<String,Object>) JSON.deserializeUntyped(response.getBody());

        ResponseToken respToken = new ResponseToken();
        respToken.token = token;
        respToken.validadeTokenUnix = String.valueOf(tokenMap.get(EXPIRES));      
        return respToken;
    }

    public class ResponseToken {
        public String token { get; set; }
        public String validadeTokenUnix { get; set; }

        public DateTime obterDataHoraValidadeToken() {
            String timestamp = validadeTokenUnix + '000';
            return DateTime.newInstance(Long.valueOf(timestamp));
        }
    }
}