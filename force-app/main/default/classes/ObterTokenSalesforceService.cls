/**
 * Classe de serviço utilizada para fornecer o access_token da ORG do SF para o consumidor de API. 
 * Autor: Leonardo Barão
 * Data: 22/08/2023
 */
@RestResource(urlMapping='/obterToken/')
global without sharing class ObterTokenSalesforceService {

    @HttpGet
    global static void getToken() {
        Map<String, Object> mapToken = obterTokenSalesforce();
        RestContext.response.addHeader('Content-Type', 'application/json');
        RestContext.response.statusCode = 200;
        RestContext.response.responseBody = Blob.valueOf(JSON.serialize(mapToken));
    }

    private static Map<String, Object> obterTokenSalesforce() {
        Log log = new Log();
        TokenOrg tokenOrg = new TokenOrg(log);
        tokenOrg.setParams('ObterTokenOrg');
        String token = tokenOrg.obter();

        if (String.isEmpty(token)) { throw new GenericException('Ocorreu um erro no GET do Token'); }

        tokenOrg.setParams('IntrospectarTokenOrg');
        TokenOrg.ResponseToken respToken = tokenOrg.introspect(token);
        
        if (String.isEmpty(respToken?.validadeTokenUnix)) { throw new GenericException('Ocorreu um erro na validação do Token'); }

        Map<String, Object> jsonOutput = new Map<String, Object>();
        jsonOutput.put('token', respToken.token);
        jsonOutput.put('validade_token', respToken.obterDataHoraValidadeToken());

        return jsonOutput;
    }    
}