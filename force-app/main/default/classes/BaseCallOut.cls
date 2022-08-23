public abstract class BaseCallOut {
    protected HttpResponse response {get; set;}
    protected HttpRestBuilder httpBuilder;
    protected HttpRequest request;

    protected Boolean sucesso() {return response.getStatusCode() == 200 || response.getStatusCode() == 201 || response.getStatusCode() == 204;}
    protected Boolean erroServico() {return response.getStatusCode() == 500;}
}