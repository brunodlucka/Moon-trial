@IsTest
public class ObterEstadosOmnibeesUseCaseTest {
    @IsTest
    public static void deveObterEstadosEsperados () {
        ObterEstadosOmnibeesUseCase obterEstadosOmnibeesUseCase = new ObterEstadosOmnibeesUseCase(
            new ObterEstadosCalloutOmnibeesStub()
        );

        List<Integer> codigosDosEstadosAtual = obterEstadosOmnibeesUseCase.executar();
        
        List<Integer> codigosDosEstadosEsperados = new List<Integer> {
            194713,
            391841,
            769148
        };

        System.assertEquals(codigosDosEstadosEsperados, codigosDosEstadosAtual);
    }

    private class ObterEstadosCalloutOmnibeesStub implements ObterEstadosOmnibeesUseCase.ObterEstadosCalloutOmnibees {
        public ObterEstadosRespostaOmnibeesStub obterPorCodigoDoPais (Integer codigoDoPais) {
            return new ObterEstadosRespostaOmnibeesStub();
        }

        public void salvarLog () {}
    }

    private class ObterEstadosRespostaOmnibeesStub implements ObterEstadosOmnibeesUseCase.ObterEstadosRespostaOmnibees {
        public List<Integer> obterCodigosDosEstados () {
            return new List<Integer> {
                194713,
                391841,
                769148
            };
        }
    }
}