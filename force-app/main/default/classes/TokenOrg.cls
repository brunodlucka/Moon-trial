public class TokenOrg {
    private static final String ACCESS_TOKEN = 'access_token';
    private static final String USERNAME = 'username';
    private static final String CLIENT_SECRET = 'client_secret';
    private static final String CLIENT_ID = 'client_id';
    private static final String PASSWORD = 'password';
    private static final String GRANT_TYPE = 'grant_type';

    Request_Parameters__c  params;
    Log log;

    public TokenOrg(String requestParameterName, Log log) {
        this.params = Request_Parameters__c.getValues(requestParameterName);
        this.log = log;
    }

    public String obter() {
        Map<String,String> paramsUrl = new Map<String,String>();
        paramsUrl.put(GRANT_TYPE, PASSWORD);
        paramsUrl.put(CLIENT_ID, params.Client_ID__c);
        paramsUrl.put(CLIENT_SECRET, params.Client_Secret__c);
        paramsUrl.put(USERNAME, params.Username__c);
        paramsUrl.put(PASSWORD, escaparParametroDaRequisicao(params.Password__c));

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

    private static String escaparParametroDaRequisicao (String parametro) {
        return EncodingUtil.urlEncode(parametro, 'UTF-8');
    }
}