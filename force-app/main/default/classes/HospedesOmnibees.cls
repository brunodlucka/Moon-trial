public class HospedesOmnibees implements ObterDisponiblidadeHoteisOmnibeesUseCase.IQuarto {
    private Integer adultos;
    private List<CriancaOmnibees> criancas;

    public void definirAdultos (Integer adultos) {
        this.adultos = adultos;
    }

    public void definirCriancas (List<CriancaOmnibees> criancas) {
        this.criancas = criancas;
    }

    public Integer getAdultos () {
        return adultos;
    }

    public List<CriancaOmnibees> getCriancas () {
        return criancas;
    }
}