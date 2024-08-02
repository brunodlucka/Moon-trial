public class AdicaoDiariasCommunityCallOut extends BaseCallOut {
    Log log;
    TokenOrg token;

    public AdicaoDiariasCommunityCallOut(Log log) {
        this.log = log;
        this.token = new TokenOrg('ObterTokenOrgComunidade', this.log);
    }

    public void adicionar(AdicaoDiariasCommunityParametros  parametros) {
        Request_Parameters__c params = Request_Parameters__c.getValues('AdicionarDiarias');
        String body = Json.serialize(new Parametros(parametros));
        String token = this.token.obter();

        Map<String,String> headers = new Map<String,String>();
        headers.put(CONTENT_TYPE, APPLICATION_JSON);
        headers.put(AUTHORIZATION, BEARER + token);

        response = new HttpRestBuilder()
            .setEndpoint(Url.getOrgDomainUrl().toExternalForm() + params.EndPoint__c)
            .setMethod(params.Method__c)
            .setHeader(headers)
            .setTimeout(Integer.valueof(params.TimeOut__c))
            .setBody(body)
            .send();
            
        if(!sucesso()) {
            throw new GenericException(response?.getBody());
        }

        this.log.add(LogTipo.ADICAO_DIARIA_COMUNIDADE, body, response?.getBody());
    }

    public class Parametros {
        AdicaoDiariasCommunityParametros parametros;
        public Parametros(AdicaoDiariasCommunityParametros parametros) {
            this.parametros = parametros;
        }
    }
}
