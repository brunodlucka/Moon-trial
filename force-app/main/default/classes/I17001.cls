public class I17001 {
    public final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    private CampoRetornoSerasa subTipo = new CampoRetornoSerasa(4,2);
    public CampoRetornoSerasa dataOcorr = new CampoRetornoSerasa(6,8);
    private CampoRetornoSerasa banco = new CampoRetornoSerasa(14,3);
    private CampoRetornoSerasa agencia = new CampoRetornoSerasa(17,4);
    public CampoRetornoSerasa qtdCheque = new CampoRetornoSerasa(21,9);
    private CampoRetornoSerasa praca = new CampoRetornoSerasa(30,4);
    private CampoRetornoSerasa uf = new CampoRetornoSerasa(34,2);
    private CampoRetornoSerasa nomeBco = new CampoRetornoSerasa(36,20);
    private CampoRetornoSerasa nomeCidade = new CampoRetornoSerasa(56,30);
    private CampoRetornoSerasa natureza = new CampoRetornoSerasa(86,2);
    private CampoRetornoSerasa fillialCnpj = new CampoRetornoSerasa(88,4);
    private CampoRetornoSerasa digDoc = new CampoRetornoSerasa(92,2);
    private CampoRetornoSerasa dataInclusao = new CampoRetornoSerasa(94,8);
    private CampoRetornoSerasa horaInclusao = new CampoRetornoSerasa(102,6);
    private CampoRetornoSerasa filler = new CampoRetornoSerasa(108,7);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaI17001(String registro) {
        tipoReg.valor = retornaValor(registro, tipoReg);
        subTipo.valor = retornaValor(registro, subTipo);
        dataOcorr.valor = retornaValor(registro, dataOcorr);
        banco.valor = retornaValor(registro, banco);
        agencia.valor = retornaValor(registro, agencia);
        qtdCheque.valor = retornaValor(registro, qtdCheque);
        praca.valor = retornaValor(registro, praca);
        uf.valor = retornaValor(registro, uf);
        nomeBco.valor = retornaValor(registro, nomeBco);
        nomeCidade.valor = retornaValor(registro, nomeCidade);
        natureza.valor = retornaValor(registro, natureza);
        fillialCnpj.valor = retornaValor(registro, fillialCnpj);
        digDoc.valor = retornaValor(registro, digDoc);
        dataInclusao.valor = retornaValor(registro, dataInclusao);
        horaInclusao.valor = retornaValor(registro, horaInclusao);
        filler.valor = retornaValor(registro, filler);
    }

}