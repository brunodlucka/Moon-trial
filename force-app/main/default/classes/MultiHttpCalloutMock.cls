/**
 * @Author: John Lima
 * @Descrição: Permite trabalhar com vários mocks em um cenário que ocorre várias chamadas http.
 * @Data: 28/09/2021
 */
public with sharing class MultiHttpCalloutMock implements HttpCalloutMock{
    Map<String, HttpCalloutMock> multList;

    public MultiHttpCalloutMock(){
        multList = new Map<String, HttpCalloutMock>();
    }

    public HTTPResponse respond(HTTPRequest req){
        HttpCalloutMock mock = multList.get(req.getEndpoint());
        System.debug(req.getEndpoint());
        System.debug(multList);
        if (mock != null){
            return mock.respond(req);
        } else{
            throw new CallOutMockException('HTTP callout not supported for test methods');
        }
    }

    public void addRequestMock(String url, HttpCalloutMock mock){
        multList.put(url, mock);
    }

    public class CallOutMockException extends Exception{
    }
}