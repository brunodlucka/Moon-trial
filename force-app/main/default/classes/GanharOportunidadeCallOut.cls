/**
 * Callout para realizar requisições HTTP no endpoint de ganhar oportunidade de adesão/reativação customizado (GanharOportunidadeController). 
 * Autor: Leonardo Barão
 * Data: 09/04/2024
 */
public class GanharOportunidadeCallOut extends BaseCallOut {
    Log log;
    TokenOrg token;

    public GanharOportunidadeCallOut(Log log) {
        this.log = log;
        this.token = new TokenOrg('ObterTokenOrgSF', this.log);
    }

    public Boolean ganharOportunidade(Id oportunidadeId, String periodoString) {

        System.debug('GanharOportunidadeCallOut | periodoString >>> ' + periodoString);

        Request_Parameters__c params = Request_Parameters__c.getValues('GanharOportunidade');
        String token = this.token.obter();

        Map<String,String> headers = new Map<String,String>();
        headers.put(AUTHORIZATION, BEARER + token);

        Periodo periodo = (Periodo) JSON.deserialize(periodoString, Periodo.class);

        String startAt = periodo.start_at != null ? periodo.start_at.substringBefore('T') : null;

        HttpRestBuilder httpBuilder = new HttpRestBuilder()
            .setEndpoint(Url.getOrgDomainUrl().toExternalForm() + params.EndPoint__c + oportunidadeId + '-' + startAt)
            .setMethod(params.Method__c)
            .setHeader(headers)
            .setTimeout(20000);

        System.debug('GanharOportunidadeCallOut | httpBuilder >>> ' + periodo);

        response = httpBuilder.send();

        Log__c logEntry = new Log__c();
        logEntry.Codigo_Resposta__c = String.valueOf(response.getStatusCode());
        logEntry.Tipo__c = LogTipo.GANHAR_OPORTUNIDADE;
        logEntry.Dados_Resposta__c = response.getBody();
        logEntry.Endpoint__c = httpBuilder.getHttpRequest().getEndpoint().replace(Url.getOrgDomainUrl().toExternalForm(), 'callout:Salesforce');
        this.log.logs.add(logEntry);

        return sucesso();
    }

    public class Periodo {
        public Integer cycle { get; set; }
        public String start_at { get; set; }
    }
}