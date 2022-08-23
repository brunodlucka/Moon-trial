public class AnteciparParcelasUseCase {
    private GerarPeriodoNaAssinaturaCallout gerarPeriodoNaAssinaturaCallout;
    private EmitirFaturaNoPeriodoCallout emitirFaturaNoPeriodoCallout;

    public AnteciparParcelasUseCase (
        GerarPeriodoNaAssinaturaCallout gerarPeriodoNaAssinaturaCallout,
        EmitirFaturaNoPeriodoCallout emitirFaturaNoPeriodoCallout
    ) {
        this.gerarPeriodoNaAssinaturaCallout = gerarPeriodoNaAssinaturaCallout;
        this.emitirFaturaNoPeriodoCallout = emitirFaturaNoPeriodoCallout;
    }

    public void executar (
        String idDaAssinaturaVindi,
        Integer quantidadeDeParcelas
    ) {
        try {
            for (Integer parcelaAtual = 0; parcelaAtual < quantidadeDeParcelas; parcelaAtual++) {
                GerarPeriodoNaAssinaturaResponse assinatura = gerarPeriodoNaAssinaturaCallout.gerarPeriodoNaAssinatura(idDaAssinaturaVindi);

                String idDoPeriodoVindi = assinatura.obterIdDoPeriodo();
    
                EmitirFaturaNoPeriodoResponse fatura = emitirFaturaNoPeriodoCallout.emitirFaturaNoPeriodo(idDoPeriodoVindi);
            }
        } catch (Exception ex) {
            throw new AnteciparParcelasException('Não foi possível antecipar as parcelas da assinatura ' + idDaAssinaturaVindi, ex);
        }
    }

    public void salvarLogs () {
        gerarPeriodoNaAssinaturaCallout.salvarLogs();
        emitirFaturaNoPeriodoCallout.salvarLogs();
    }

    public interface GerarPeriodoNaAssinaturaCallout {
        void salvarLogs();
        GerarPeriodoNaAssinaturaResponse gerarPeriodoNaAssinatura(String idDaAssinaturaVindi);
    }

    public interface GerarPeriodoNaAssinaturaResponse {
        String obterIdDoPeriodo();
    }

    public interface EmitirFaturaNoPeriodoCallout {
        void salvarLogs();
        EmitirFaturaNoPeriodoResponse emitirFaturaNoPeriodo(String idDoPeriodoVindi);
    }

    public interface EmitirFaturaNoPeriodoResponse {}

    class AnteciparParcelasException extends Exception {}
}