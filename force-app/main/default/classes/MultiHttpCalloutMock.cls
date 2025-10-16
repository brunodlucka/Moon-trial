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
    
    public class CallOutMockException extends Exception {}
}