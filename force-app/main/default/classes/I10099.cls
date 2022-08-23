public class I10099 {
    public final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    public CampoRetornoSerasa subTipo = new CampoRetornoSerasa(4,2);
    private CampoRetornoSerasa filler1 = new CampoRetornoSerasa(6,87);
    private CampoRetornoSerasa codRetorno = new CampoRetornoSerasa(93,2);
    private CampoRetornoSerasa ccfIndisp = new CampoRetornoSerasa(95,1);
    private CampoRetornoSerasa filler2 = new CampoRetornoSerasa(96,19);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaI10099(String registro) {
        tipoReg.valor = retornaValor(registro, tipoReg);
        subTipo.valor = retornaValor(registro, subTipo);
        filler1.Valor = retornaValor(registro, filler1);
        codRetorno.valor = retornaValor(registro, codRetorno);
        ccfIndisp.valor =retornaValor(registro, ccfIndisp);
        filler2.valor = retornaValor(registro, filler2);
    }

}