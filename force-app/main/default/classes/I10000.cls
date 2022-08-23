public class I10000 {
    public final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    private CampoRetornoSerasa subTipo = new CampoRetornoSerasa(4,2);
    public CampoRetornoSerasa nome = new CampoRetornoSerasa(6,70);
    public CampoRetornoSerasa dataConfirm = new CampoRetornoSerasa(76,8);
    public CampoRetornoSerasa codSitCad = new CampoRetornoSerasa(84,1);
    public CampoRetornoSerasa dataSit = new CampoRetornoSerasa(85,8);
    private CampoRetornoSerasa codRetorno = new CampoRetornoSerasa(93,2);
    private CampoRetornoSerasa ccfIndisp = new CampoRetornoSerasa(95,1);
    private CampoRetornoSerasa filler = new CampoRetornoSerasa(96,19);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaI10000(String registro) {
        tipoReg.valor = retornaValor(registro, tipoReg);
        subTipo.valor = retornaValor(registro, subTipo);
        nome.valor = retornaValor(registro, nome);
        dataConfirm.valor = retornaValor(registro, dataConfirm);
        codSitCad.valor = retornaValor(registro, codSitCad);
        dataSit.valor = retornaValor(registro, dataSit);
        codRetorno.valor = retornaValor(registro, codRetorno);
        ccfIndisp.valor = retornaValor(registro, ccfIndisp);
        filler.valor = retornaValor(registro, filler);
    }

}