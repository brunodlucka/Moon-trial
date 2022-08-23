public class HospedesNomeadosOmnibees {
    public List<AdultoNomeadoOmnibees> adultos;
    public List<CriancaNomeadaOmnibees> criancas;

    public void definirAdultos (List<AdultoNomeadoOmnibees> adultos) {
        this.adultos = adultos;
    }

    public void definirCriancas (List<CriancaNomeadaOmnibees> criancas) {
        this.criancas = criancas;
    }

    public List<AdultoNomeadoOmnibees> obterAdultos () {
        return adultos;
    }

    public List<CriancaNomeadaOmnibees> obterCriancas () {
        return criancas;
    }
}