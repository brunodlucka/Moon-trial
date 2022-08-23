public class OpportunityCallOut extends BaseCallOut {
	private static final String BEARER = 'Bearer ';
	private static final String AUTHORIZATION = 'Authorization';
	private static final String APPLICATION_JSON = 'application/json';
	private static final String CONTENT_TYPE = 'Content-Type';
    Log log;
    Id quote;
    TokenOrg token;

    public OpportunityCallOut(Log log) {
        this.log = log;
        this.token = new TokenOrg('ObterTokenOrg', this.log);
    }

    public void atualizar(Opportunity oportunidade, String id) {
        Request_Parameters__c params = Request_Parameters__c.getValues('GanharOportunidade');
        String body = Json.serialize(oportunidade);
        String token = this.token.obter();

        Map<String,String> headers = new Map<String,String>();
        headers.put(CONTENT_TYPE, APPLICATION_JSON);
        headers.put(AUTHORIZATION, BEARER + token);

        HttpResponse response = new HttpRestBuilder()
            .setEndpoint(params.EndPoint__c + id)
            .setMethod(params.Method__c)
            .setHeader(headers)
            .setBody(body)
            .send();

        this.log.add(LogTipo.INTEGRACAO_ATUALIZACAO_OPORTUNIDADE, body, response?.getBody());
    }
}