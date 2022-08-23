public class I22000 {
    public final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    private CampoRetornoSerasa subTipo = new CampoRetornoSerasa(4,2);
    public CampoRetornoSerasa dataInicial = new CampoRetornoSerasa(6,8);
    public CampoRetornoSerasa dataFinal = new CampoRetornoSerasa(14,8);
    public CampoRetornoSerasa qtdeTotal = new CampoRetornoSerasa(22,9);
    public CampoRetornoSerasa preco = new CampoRetornoSerasa(31,15);
    private CampoRetornoSerasa tipoOcor = new CampoRetornoSerasa(46,1);
    public CampoRetornoSerasa origem = new CampoRetornoSerasa(47,16);
    private CampoRetornoSerasa filler = new CampoRetornoSerasa(63,52);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaI22000(String registro){
        tipoReg.valor = retornaValor(registro, tipoReg);
        subTipo.valor = retornaValor(registro, subTipo);
        dataInicial.valor = retornaValor(registro, dataInicial);
        dataFinal.valor = retornaValor(registro, dataFinal);
        qtdeTotal.valor = retornaValor(registro, qtdeTotal);
        preco.valor = retornaValor(registro, preco);
        origem.valor =retornaValor(registro, origem);
        tipoOcor.valor = retornaValor(registro, tipoOcor);
        filler.valor = retornaValor(registro, filler);
    }


}