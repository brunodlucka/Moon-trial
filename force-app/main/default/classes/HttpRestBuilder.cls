public class HttpRestBuilder {
    @testVisible
    private static final String EXCEPTION_MESSAGE = 'Não foi possível encontrar Custom Settings: ';
    @testVisible
    private HttpRequest httpRequest;
    private HttpResponse httpResponse;
    private Request_Parameters__c requestParameters;

    public HttpRestBuilder() {
        this.httpRequest = new HttpRequest();
        this.httpResponse = new HttpResponse();
    }

    public HttpRestBuilder setCustomSettings(String requestParameterName) {

        this.requestParameters = Request_Parameters__c.getInstance(requestParameterName);
        if (requestParameters == null) {
            throw new RequestParametersNotFoundException(EXCEPTION_MESSAGE + requestParameterName);
        }

        fillParamsConfig();
        return this;
    }

    public void fillParamsConfig() {
        if(fillNamedCredentials()) {
            setEndpoint('callout:' + this.requestParameters.Named_Credential__c + this.requestParameters.Endpoint__c);
        }else {
            setEndpoint(this.requestParameters.Endpoint__c);
        }
        setMethod(this.requestParameters.Method__c);
        setContentType(this.requestParameters.Content_Type__c);
        setTimeout(Integer.valueof(this.requestParameters.TimeOut__c));
    }

    private Boolean fillNamedCredentials(){return String.isNotBlank(this.requestParameters.Named_Credential__c);}

    public HttpRestBuilder setEndpoint(String endpoint) {
        this.httpRequest.setEndpoint(endpoint);
        return this;
    }

    public HttpRequest getHttpRequest() {return this.httpRequest;}

    public HttpRestBuilder setMethod(String method) {
        this.httpRequest.setMethod(method);
        return this;
    }

    public HttpRestBuilder setTimeout(Integer timeout) {
        this.httpRequest.setTimeout(timeout);
        return this;
    }

    public HttpRestBuilder setContentType(String contentType) {
        setHeader(new Map<String,String>{'Content-Type' => contentType});
        return this;
    }

    public HttpRestBuilder setHeader(Map<String,String> headers) {
        if (headers != null && !headers.isEmpty()) {
            for (String key : headers.keySet()) {
                if (headers.get(key) != null) {
                    this.httpRequest.setHeader(key, headers.get(key));
                }
            }
        }
        return this;
    }

    public HttpRestBuilder setBody(String body) {
        this.httpRequest.setBody(body);
        return this;
    }

    public HttpRestBuilder addPath(String path) {
        String endpoint = this.httpRequest.getEndpoint() + path;
        setEndpoint(endpoint);
        return this;
    }

    public HttpRestBuilder setParams(Map<String, String> mapParams) {
        if (mapParams != null && !mapParams.isEmpty()) {
            String endpoint = this.httpRequest.getEndpoint();
            endpoint += buildStringParameter(mapParams);
            setEndpoint(endpoint);
        }
        System.debug('endpoint>>>'+this.httpRequest.getEndpoint());
        return this;
    }

    public HttpResponse send(){
        System.debug('URL:' + this.httpRequest.getEndpoint());
        Http http = new Http();
        return http.send(this.httpRequest);
    }

    private String buildStringParameter(Map<String, String> parameters) {
        String params = '?';
        Boolean isFirstParameter = true;
        for (String key : parameters.keySet()) {
            if (isFirstParameter){
                params += key + '=' + parameters.get(key);
                isFirstParameter = false;
            }else {
                params += '&' + key + '=' + parameters.get(key);
            }
        }
        return params;
    }

    public HttpRestBuilder mergeEndpointField (String fieldName, String fieldValue) {
        String mergedEndpoint = this.httpRequest.getEndpoint()
            .replace(fieldName, fieldValue);

        this.httpRequest.setEndpoint(mergedEndpoint);

        return this;
    }

    public class RequestParametersNotFoundException extends Exception {}
}