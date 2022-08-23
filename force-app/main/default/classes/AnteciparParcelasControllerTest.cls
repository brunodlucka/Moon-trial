@IsTest
public class AnteciparParcelasControllerTest {
    @IsTest
    public static void deveObterSucesso () {
        insert FaturaVindiCalloutFixtures.criarParametroDeCriacaoDeFaturaNoPeriodo();
        insert AssinaturaVindiCalloutFixtures.criarParametroGerarPeriodoNaAssinaturaVindi();

        HttpCalloutMock mock = AnteciparParcelasControllerFixtures.criarMocksDeCallouts();
        
        Test.setMock(HttpCalloutMock.class, mock);

        AnteciparParcelasController.AnteciparParcelasInput entrada = new AnteciparParcelasController.AnteciparParcelasInput();

        entrada.definirIdDaAssinaturaVindi('146810');
        entrada.definirQuantidadeDeParcelas(2);

        List<AnteciparParcelasController.AnteciparParcelasInput> entradas = new List<AnteciparParcelasController.AnteciparParcelasInput> {
            entrada
        };

        Test.startTest();

        List<AnteciparParcelasController.AnteciparParcelasOutput> saidas = AnteciparParcelasController.executar(entradas);

        Test.stopTest();

        System.assertEquals(1, saidas.size());

        for (AnteciparParcelasController.AnteciparParcelasOutput saida : saidas) {
            System.assert(saida.obterSucesso());
        }
    }
}