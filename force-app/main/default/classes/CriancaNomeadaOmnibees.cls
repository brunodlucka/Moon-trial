public class CriancaNomeadaOmnibees {
    private String nome;
    private Integer idade;

    public void definirNome (String nome) {
        this.nome = nome;
    }

    public void definirIdade (Integer idade) {
        this.idade = idade;
    }

    public String obterNome () {
        return nome;
    }

    public Integer obterIdade () {
        return idade;
    }
}