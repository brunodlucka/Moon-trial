public class AdultoNomeadoOmnibees {
    private String nome;
    private Boolean principal;

    public void definirPrincipal (Boolean principal) {
        this.principal = principal;
    }

    public void definirNome (String nome) {
        this.nome = nome;
    }

    public String obterNome () {
        return nome;
    }

    public Boolean obterPrincipal () {
        return principal;
    }
}