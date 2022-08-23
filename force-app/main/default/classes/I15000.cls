public with sharing class I15000 {
    public final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    private CampoRetornoSerasa subTipo = new CampoRetornoSerasa(4,2);
    public CampoRetornoSerasa dataInical = new CampoRetornoSerasa(6,8);
    public CampoRetornoSerasa dataFinal = new CampoRetornoSerasa(14,8);
    public CampoRetornoSerasa qtdeTotal = new CampoRetornoSerasa(22,9);
    public CampoRetornoSerasa preco = new CampoRetornoSerasa(31,15);
    public CampoRetornoSerasa origem = new CampoRetornoSerasa(46,16);
    private CampoRetornoSerasa filler = new CampoRetornoSerasa(62,53);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaI15000(String registro) {
        tipoReg.valor = retornaValor(registro, tipoReg);
        subTipo.valor = retornaValor(registro, subTipo);
        dataInical.valor = retornaValor(registro, dataInical);
        dataFinal.valor = retornaValor(registro, dataFinal);
        qtdeTotal.valor = retornaValor(registro, qtdeTotal);
        preco.valor = retornaValor(registro, preco);
        origem.valor = retornaValor(registro, origem);
        filler.valor = retornaValor(registro, filler);
    }

}