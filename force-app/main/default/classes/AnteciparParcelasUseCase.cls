public class AnteciparParcelasUseCase {
    Id contaId;
    String idDaAssinaturaVindi;
    Integer quantidadeDeParcelas;
    Log log;

    AssinaturaVindiCallout assinaturaVindiCallout;
    FaturaVindiCallout faturaVindiCallout;

    public AnteciparParcelasUseCase(Id contaId, String idDaAssinaturaVindi, Integer quantidadeDeParcelas) {
        this.contaId = contaId;
        this.idDaAssinaturaVindi = idDaAssinaturaVindi;
        this.quantidadeDeParcelas = quantidadeDeParcelas;
        this.log = new Log();
        this.assinaturaVindiCallout = new AssinaturaVindiCallout(this.log);
        this.faturaVindiCallout = new FaturaVindiCallout(this.log);
    }

    public Boolean executar() {
        Boolean retornoAntecipar;

        try {
            for (Integer parcelaAtual = 0; parcelaAtual < this.quantidadeDeParcelas; parcelaAtual++) {
                AssinaturaVindiCallout.SubscriptionResponse assinatura = this.assinaturaVindiCallout.gerarPeriodoNaAssinatura(this.idDaAssinaturaVindi);

                String idDoPeriodoVindi = assinatura.obterIdDoPeriodo();
    
                this.faturaVindiCallout.emitirFaturaNoPeriodo(idDoPeriodoVindi);
            }
            retornoAntecipar = true;
        } catch (Exception ex) {
            retornoAntecipar = false;
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.contaId);
            this.log.salvar();
        }

        return retornoAntecipar;
    }
}