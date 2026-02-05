/**
 * Callout para realizar requisições HTTP nos endpoints de upgrade de plano no SF. 
 * Autor: Leonardo Barão
 * Data: 22/12/2023
 */
public class UpgradePlanoCommunityCallout extends BaseCallOut {
    Log log;
    TokenOrg token;

    public UpgradePlanoCommunityCallout(Log log) {
        this.log = log;
        this.token = new TokenOrg('ObterTokenOrgComunidade', this.log);
    }

    public String upgrade(UpgradePlanoCommunityParametros parametros){
        String body = JSON.serialize(parametros);

        return realizarUpgrade(body);
    }

    public String upgrade(UpgradePlanoAbstract.UpgradePlanoParametros parametros) {
        String body = JSON.serialize(new Parametros(parametros));
        
        return realizarUpgrade(body);
    }

    public String realizarUpgrade(String body) {
        Request_Parameters__c params = Request_Parameters__c.getValues('UpgradePlano');

        String token = this.token.obter();

        Map<String,String> headers = new Map<String,String>();
        headers.put(CONTENT_TYPE, APPLICATION_JSON);
        headers.put(AUTHORIZATION, BEARER + token);

        HttpRestBuilder httpBuilder = new HttpRestBuilder()
            .setEndpoint(Url.getOrgDomainUrl().toExternalForm() + params.EndPoint__c)
            .setMethod(params.Method__c)
            .setHeader(headers)
            .setTimeout(60000)
            .setBody(body);

        response = httpBuilder.send();

        this.log.add(httpBuilder.getHttpRequest(), response, LogTipo.UPGRADE_PLANO_COMUNIDADE);

        if(!sucesso()) {
            throw new GenericException(response?.getBody());
        }

        return response.getBody();
    }

    public class Parametros {
        UpgradePlanoAbstract.UpgradePlanoParametros parametros;
        public Parametros(UpgradePlanoAbstract.UpgradePlanoParametros parametros) {
            this.parametros = parametros;
        }
    }
}