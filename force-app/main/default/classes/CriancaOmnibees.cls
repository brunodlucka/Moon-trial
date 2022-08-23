public class CriancaOmnibees implements ObterDisponiblidadeHoteisOmnibeesUseCase.ICrianca {
    private Integer idade;
        
    public void definirIdade (Integer idade) {
        this.idade = idade;
    }

    public Integer getIdade () {
        return idade;
    }
}