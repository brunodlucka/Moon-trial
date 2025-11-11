public class AdultoNomeadoOmnibees {
    private String nome;
    private Boolean principal;
    private Date dataNascimento;
    private String telefoneContato;
    private String cpf;

    public void definirPrincipal (Boolean principal) {
        this.principal = principal;
    }

    public void definirNome (String nome) {
        this.nome = nome;
    }

    public void definirDataNascimento (Date dataNascimento) {
        this.dataNascimento = dataNascimento;
    }

    public void definirTelefoneContato (String telefoneContato) {
        this.telefoneContato = telefoneContato;
    }

    public void definirCpf (String cpf) {
        this.cpf = cpf;
    }

    public String obterNome () {
        return nome;
    }

    public Boolean obterPrincipal () {
        return principal;
    }

    public Date obterDataNascimento () {
        return dataNascimento;
    }

    public String obterTelefoneContato () {
        return telefoneContato;
    }

    public String obterCpf () {
        return cpf;
    }
}