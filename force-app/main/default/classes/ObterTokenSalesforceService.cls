/**
 * Classe de serviço utilizada para fornecer o access_token da ORG do SF para o consumidor de API. 
 * Autor: Leonardo Barão
 * Data: 22/08/2023
 */
@RestResource(urlMapping='/obterToken/')
global without sharing class ObterTokenSalesforceService {

    @HttpGet
    global static String getToken() {
        return obterTokenSalesforce();
    }    

    private static String obterTokenSalesforce() {
        Log log = new Log();
        TokenOrg tokenOrg = new TokenOrg('ObterTokenOrg', log);
        String token = tokenOrg.obter();

        if (String.isEmpty(token)) { throw new GenericException('Ocorreu um erro no GET do Token'); }
        
        return token;
    }    
}