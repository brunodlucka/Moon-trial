/**
 * @Author: John Lima
 * @Descrição: Permite trabalhar com vários mocks em um cenário que ocorre várias chamadas http.
 * @Data: 28/09/2021
 */
@isTest
public class MultiHttpCalloutMock implements HttpCalloutMock{
    Map<String, HttpCalloutMock> mocks;
	private Boolean validarOrdemDeChamada = false;    
    
    public MultiHttpCalloutMock () {
        mocks = new Map<String, HttpCalloutMock>();
    }

    public HTTPResponse respond (HTTPRequest request) {
        String endpoint = request.getEndpoint();
		
        if(this.validarOrdemDeChamada) {
            Integer ordem = Limits.getCallouts();
            endpoint = endpoint + '{' +  ordem + '}';     
            System.debug('Callout Nº:'+ ordem);
        }
        
        System.debug('Mocks:'+ mocks);	
        System.debug('URL da requisição: ' + endpoint);
        
        HttpCalloutMock mock = mocks.get(endpoint);
        
        if (mock == null) {
            // Tentativa de correspondência parcial
            for (String key : mocks.keySet()) {
                if (isSimilarEndpoint(endpoint, key)) {
                    mock = mocks.get(key);
                    break;
                }
            }
        }

        if (mock == null) {
            Assert.fail('Endpoint `' + endpoint + '` was not mocked.');
            throw new CallOutMockException('Endpoint `' + endpoint + '` was not mocked.');

        }

        return mock.respond(request);
    }

    public void addRequestMock (String url, HttpCalloutMock mock) {
        mocks.put(url, mock);
    }
	
    public void  validarOrdemChamada() {
        this.validarOrdemDeChamada = true;
    }
    private static Boolean isSimilarEndpoint(String endpoint1, String endpoint2) {
        try {
            // Extrai partes
            Url url1 = new Url(endpoint1);
            Url url2 = new Url(endpoint2);

            // 1. Domínio igual
            if (url1.getHost() != url2.getHost()) return false;

            // 2. Path igual
            if (url1.getPath() != url2.getPath()) return false;

            // 3. Chaves da query string iguais
            Map<String, String> params1 = parseQuery(url1.getQuery());
            Map<String, String> params2 = parseQuery(url2.getQuery());

            Set<String> keys1 = new Set<String>(params1.keySet());
            Set<String> keys2 = new Set<String>(params2.keySet());

            return keys1 == keys2;
        } catch (Exception e) {
            System.debug('Erro comparando endpoints: ' + e.getMessage());
            return false;
        }
    }
    private static Map<String, String> parseQuery(String query) {
        Map<String, String> result = new Map<String, String>();
        if (String.isBlank(query)) return result;

        for (String pair : query.split('&')) {
            List<String> parts = pair.split('=');
            if (parts.size() > 0) {
                String key = EncodingUtil.urlDecode(parts[0], 'UTF-8');
                String value = parts.size() > 1 ? EncodingUtil.urlDecode(parts[1], 'UTF-8') : '';
                result.put(key, value);
            }
        }
        return result;
    }

    
    public class CallOutMockException extends Exception {}
}