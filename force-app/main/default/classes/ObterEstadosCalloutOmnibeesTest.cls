@IsTest
public class ObterEstadosCalloutOmnibeesTest {
    @TestSetup
    static void configurar () {       
        insert ObterEstadosCalloutOmnibeesFixtures.criarConfiguracaoObterEstadosOmnibees();
    }

    @IsTest
    public static void deveObterCodigosDosEstadosPreenchidoQuandoHouverSucesso () {
        Test.setMock(HttpCalloutMock.class, ObterEstadosCalloutOmnibeesFixtures.criarMockDeSucesso());
        
        ObterEstadosCalloutOmnibees callout = new ObterEstadosCalloutOmnibees();

        Test.startTest();

        ObterEstadosCalloutOmnibees.ObterEstadosRespostaOmnibees resposta = callout.obterPorCodigoDoPais(40);

        Test.stopTest();

        List<Integer> codigosDosEstados = resposta.obterCodigosDosEstados();

        List<Integer> codigosDosEstadosEsperado = new List<Integer> {
            7553373,
            7793334,
            6400497
        };

        System.assertEquals(codigosDosEstadosEsperado, codigosDosEstados);
    }

    @IsTest
    public static void deveObterCodigosDosEstadosVazioQuandoPaisNaoForEncontrado () {
        Test.setMock(HttpCalloutMock.class, ObterEstadosCalloutOmnibeesFixtures.criarMockDePaisNaoEncontrado());
        
        ObterEstadosCalloutOmnibees callout = new ObterEstadosCalloutOmnibees();

        Test.startTest();

        ObterEstadosCalloutOmnibees.ObterEstadosRespostaOmnibees resposta = callout.obterPorCodigoDoPais(1);

        Test.stopTest();

        List<Integer> codigosDosEstados = resposta.obterCodigosDosEstados();

        System.assert(codigosDosEstados.isEmpty());
    }
}