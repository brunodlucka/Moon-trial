public class ObterEstadosOmnibeesUseCase {
    private static final Integer CODIGO_DO_BRASIL_OMNIBEES = 40;

    private ObterEstadosCalloutOmnibees obterEstadosCalloutOmnibees;

    public ObterEstadosOmnibeesUseCase (ObterEstadosCalloutOmnibees obterEstadosCalloutOmnibees) {
        this.obterEstadosCalloutOmnibees = obterEstadosCalloutOmnibees;
    }

    public List<Integer> executar () {
        ObterEstadosRespostaOmnibees resposta = obterEstadosCalloutOmnibees.obterPorCodigoDoPais(CODIGO_DO_BRASIL_OMNIBEES);

        obterEstadosCalloutOmnibees.salvarLog();

        return resposta.obterCodigosDosEstados();
    }

    public interface ObterEstadosCalloutOmnibees {
        void salvarLog();
        ObterEstadosRespostaOmnibees obterPorCodigoDoPais(Integer codigoDoPais);
    }

    public interface ObterEstadosRespostaOmnibees {
        List<Integer> obterCodigosDosEstados();
    }
}