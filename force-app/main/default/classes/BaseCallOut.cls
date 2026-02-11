public abstract class BaseCallOut {
    protected final String BEARER = 'Bearer ';
	protected final String AUTHORIZATION = 'Authorization';
	protected final String APPLICATION_JSON = 'application/json';
	protected final String CONTENT_TYPE = 'Content-Type';
    
    protected HttpResponse response {get; set;}
    protected HttpRestBuilder httpBuilder;
    protected HttpRequest request;

    protected Boolean sucesso() {return response.getStatusCode() == 200 || response.getStatusCode() == 201 || response.getStatusCode() == 204;}
    protected Boolean erroServico() {return response.getStatusCode() == 500;}
    protected Boolean limiteRequisicoesAtingido() {return response.getStatusCode() == 429;} // Utilizado no processo de Retry Vindi
}