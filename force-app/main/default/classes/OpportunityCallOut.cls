public class OpportunityCallOut extends BaseCallOut {

    Log log;
    TokenOrg token;

    public OpportunityCallOut(Log log) {
        this.log = log;
        this.token = new TokenOrg('ObterTokenOrg', this.log);
    }

    public void atualizar(Opportunity oportunidade, String id) {
        Request_Parameters__c params = Request_Parameters__c.getValues('AtualizarOportunidade');
        String body = Json.serialize(oportunidade);
        String token = this.token.obter();

        Map<String,String> headers = new Map<String,String>();
        headers.put(CONTENT_TYPE, APPLICATION_JSON);
        headers.put(AUTHORIZATION, BEARER + token);

        HttpResponse response = new HttpRestBuilder()
            .setEndpoint(Url.getOrgDomainUrl().toExternalForm() + params.EndPoint__c + id)
            .setMethod(params.Method__c)
            .setHeader(headers)
            .setBody(body)
            .send();

        this.log.add(LogTipo.INTEGRACAO_ATUALIZACAO_OPORTUNIDADE, body, response?.getBody());
    }
}