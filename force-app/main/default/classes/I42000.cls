public class I42000 {
    public final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    private CampoRetornoSerasa subTipo = new CampoRetornoSerasa(4,2);
    private CampoRetornoSerasa codRetorno = new CampoRetornoSerasa(6,2);
    private CampoRetornoSerasa codScoring = new CampoRetornoSerasa(8,4);
    public CampoRetornoSerasa pontuacao = new CampoRetornoSerasa(12,6);
    private CampoRetornoSerasa scorMensal = new CampoRetornoSerasa(18,78);
    public CampoRetornoSerasa percentual = new CampoRetornoSerasa(96,5);
    private CampoRetornoSerasa filler = new CampoRetornoSerasa(101,14);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaI42000(String registro){
        tipoReg.valor = retornaValor(registro, tipoReg);
        subTipo.valor = retornaValor(registro, subTipo);
        codRetorno.valor = retornaValor(registro, codRetorno);
        codScoring.valor = retornaValor(registro, codScoring);
        pontuacao.valor = retornaValor(registro, pontuacao);
        scorMensal.valor = retornaValor(registro, scorMensal);
        percentual.valor = retornaValor(registro, percentual);
        filler.valor = retornaValor(registro, filler);
    }

    // public CampoRetornoSerasa getTipoReg() {
    //     return tipoReg;
    // }

    // public void setTipoReg(CampoRetornoSerasa tipoReg) {
    //     this.tipoReg = tipoReg;
    // }

    // public CampoRetornoSerasa getSubTipo() {
    //     return subTipo;
    // }

    // public void setSubTipo(CampoRetornoSerasa subTipo) {
    //     this.subTipo = subTipo;
    // }

    // public CampoRetornoSerasa getCodRetorno() {
    //     return codRetorno;
    // }

    // public void setCodRetorno(CampoRetornoSerasa codRetorno) {
    //     this.codRetorno = codRetorno;
    // }

    // public CampoRetornoSerasa getCodScoring() {
    //     return codScoring;
    // }

    // public void setCodScoring(CampoRetornoSerasa codScoring) {
    //     this.codScoring = codScoring;
    // }

    // public CampoRetornoSerasa getPontuacao() {
    //     return pontuacao;
    // }

    // public void setPontuacao(CampoRetornoSerasa pontuacao) {
    //     this.pontuacao = pontuacao;
    // }

    // public CampoRetornoSerasa getScorMensal() {
    //     return scorMensal;
    // }

    // public void setScorMensal(CampoRetornoSerasa scorMensal) {
    //     this.scorMensal = scorMensal;
    // }

    // public CampoRetornoSerasa getPercentual() {
    //     return percentual;
    // }

    // public void setPercentual(CampoRetornoSerasa percentual) {
    //     this.percentual = percentual;
    // }

    // public CampoRetornoSerasa getFiller() {
    //     return filler;
    // }

    // public void setFiller(CampoRetornoSerasa filler) {
    //     this.filler = filler;
    // }
}