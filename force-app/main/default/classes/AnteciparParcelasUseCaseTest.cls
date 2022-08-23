@IsTest
public class AnteciparParcelasUseCaseTest {
    @IsTest
    public static void deveAnteciparParcelas () {
        String idDeAssinaturaVindi = '9471953';
        Integer quantidadeDeParcelas = 3;

        GerarPeriodoNaAssinaturaCalloutMock gerarPeriodoNaAssinaturaCalloutMock = new GerarPeriodoNaAssinaturaCalloutMock();
        EmitirFaturaNoPeriodoCalloutMock emitirFaturaNoPeriodoCalloutMock = new EmitirFaturaNoPeriodoCalloutMock();

        AnteciparParcelasUseCase anteciparParcelasUseCase = new AnteciparParcelasUseCase(
            gerarPeriodoNaAssinaturaCalloutMock,
            emitirFaturaNoPeriodoCalloutMock
        );

        anteciparParcelasUseCase.executar(idDeAssinaturaVindi, quantidadeDeParcelas);

        anteciparParcelasUseCase.salvarLogs();

        List<String> idsDeAssinaturaVindiPassados = gerarPeriodoNaAssinaturaCalloutMock.obterIdsDaAssinaturaVindiPassados();
        List<String> idsDoPeriodoVindiPassados = emitirFaturaNoPeriodoCalloutMock.obterIdsDoPeriodoVindiPassados();

        System.assertEquals(3, idsDeAssinaturaVindiPassados.size());

        for (String idDeAssinaturaVindiPassado : idsDeAssinaturaVindiPassados) {
            System.assertEquals(idDeAssinaturaVindiPassado, idDeAssinaturaVindi);
        }

        String idDoPeriodoVindiEsperado = '678486';

        System.assertEquals(3, idsDoPeriodoVindiPassados.size());

        for (String idDoPeriodoVindiPassado : idsDoPeriodoVindiPassados) {
            System.assertEquals(idDoPeriodoVindiPassado, idDoPeriodoVindiEsperado);
        }

        Boolean logsDaGeracaoDePeriodoForamSalvos = gerarPeriodoNaAssinaturaCalloutMock.obterLogsForamSalvos();
        Boolean logsDaEmissaoDeFaturaForamSalvos = emitirFaturaNoPeriodoCalloutMock.obterLogsForamSalvos();

        System.assert(logsDaGeracaoDePeriodoForamSalvos, 'Os logs da geração de período na assinatura não foram salvos');
        System.assert(logsDaEmissaoDeFaturaForamSalvos, 'Os logs da emissão de fatura no período não foram salvos');
    }

    public class GerarPeriodoNaAssinaturaCalloutMock implements AnteciparParcelasUseCase.GerarPeriodoNaAssinaturaCallout {
        private Boolean logsForamSalvos;
        private List<String> idsDaAssinaturaVindiPassados;

        GerarPeriodoNaAssinaturaCalloutMock () {
            logsForamSalvos = false;
            idsDaAssinaturaVindiPassados = new List<String>();
        }

        public Boolean obterLogsForamSalvos () {
            return logsForamSalvos;
        }

        public List<String> obterIdsDaAssinaturaVindiPassados () {
            return idsDaAssinaturaVindiPassados;
        }

        public GerarPeriodoNaAssinaturaResponseStub gerarPeriodoNaAssinatura (String idDaAssinaturaVindi) {
            idsDaAssinaturaVindiPassados.add(idDaAssinaturaVindi);

            return new GerarPeriodoNaAssinaturaResponseStub();
        }

        public void salvarLogs () {
            logsForamSalvos = true;
        }
    }

    public class GerarPeriodoNaAssinaturaResponseStub implements AnteciparParcelasUseCase.GerarPeriodoNaAssinaturaResponse {
        public String obterIdDoPeriodo () {
            return '678486';
        }
    }

    public class EmitirFaturaNoPeriodoCalloutMock implements AnteciparParcelasUseCase.EmitirFaturaNoPeriodoCallout {
        private Boolean logsForamSalvos;
        private List<String> idsDoPeriodoVindiPassados;

        public EmitirFaturaNoPeriodoCalloutMock () {
            logsForamSalvos = false;
            idsDoPeriodoVindiPassados = new List<String>();
        }

        public List<String> obterIdsDoPeriodoVindiPassados () {
            return idsDoPeriodoVindiPassados;
        }

        public Boolean obterLogsForamSalvos () {
            return logsForamSalvos;
        }

        public EmitirFaturaNoPeriodoResponseStub emitirFaturaNoPeriodo (String idDoPeriodoVindi) {
            idsDoPeriodoVindiPassados.add(idDoPeriodoVindi);

            return new EmitirFaturaNoPeriodoResponseStub();
        }

        public void salvarLogs () {
            logsForamSalvos = true;
        }
    }

    public class EmitirFaturaNoPeriodoResponseStub implements AnteciparParcelasUseCase.EmitirFaturaNoPeriodoResponse {}
}