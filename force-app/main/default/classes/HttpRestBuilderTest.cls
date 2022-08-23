@isTest
public class HttpRestBuilderTest {
    
    @TestSetup
    public static void setup() {
       
        List<Request_Parameters__c> listRequest = new List<Request_Parameters__c>();

        Request_Parameters__c param = new Request_Parameters__c();
        param.Name = 'Teste';
        param.Endpoint__c = 'www.teste.com/api';
        param.Content_Type__c = 'Application/json';
        param.Method__c = 'GET';
        param.TimeOut__c = 20000; 
        listRequest.add(param); 
        
        param = new Request_Parameters__c();
        param.Name = 'TesteComNamedCredential';
        param.Endpoint__c = 'www.teste.com/api';
        param.Content_Type__c = 'Application/json';
        param.Method__c = 'GET';
        param.Named_Credential__c = 'namedCredential';
        param.TimeOut__c = 20000; 
        listRequest.add(param);

        insert listRequest;
    }

    @isTest
    public static void devePreencherHttpRequestComDadosDaCustomSettings() {

        HttpRestBuilder builder = new HttpRestBuilder();
        builder.setCustomSettings('Teste');
        System.assertEquals('www.teste.com/api', builder.httpRequest.getEndpoint());  
        System.assertEquals('Application/json', builder.httpRequest.getHeader('Content-Type'));  
        System.assertEquals('GET', builder.httpRequest.getMethod());  
    }

    @isTest
    public static void devePreencherEndpointComPathEParametrosAdicionais() {
        Map<String,String> mapParams = new Map<String, String>{'FirstName' => 'João', 'LastName' => 'Pedro'}; 
        HttpRestBuilder builder = new HttpRestBuilder();
        builder
            .setCustomSettings('Teste')
            .addPath('/customer')
            .setParams(mapParams);

        System.assertEquals('www.teste.com/api/customer?FirstName=João&LastName=Pedro', builder.httpRequest.getEndpoint());
    }

    @isTest
    public static void devePreencherEndpointComConvencaoNamedCredential() {
        HttpRestBuilder builder = new HttpRestBuilder();
        builder
            .setCustomSettings('TesteComNamedCredential');

        System.assert(builder.httpRequest.getEndpoint().contains('callout:'), 'Deveria conter a convenção "callout:"');
    }
    
    @isTest
    public static void devePreencherBody() {
        String body = '{"Teste":"Teste"}';
        HttpRestBuilder builder = new HttpRestBuilder();
        builder
            .setCustomSettings('Teste')
            .addPath('/customers')
            .setBody(body);

        System.assertEquals(body, builder.httpRequest.getBody(), 'O Body da  requisição  deveria conter o JSON : ' + body);
    }

    @isTest
    public static void deveLancarExcecaoAoNaoEncontrarCustomSetting() {
        HttpRestBuilder builder = new HttpRestBuilder();
        try{
            builder.setCustomSettings('RequestParameterNaoCadastrado');
        }catch(Exception e){
           System.assert(e.getMessage().contains(HttpRestBuilder.EXCEPTION_MESSAGE));
        }
    }
}