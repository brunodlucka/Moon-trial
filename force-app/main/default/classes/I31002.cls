public class I31002 {
    public final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    private CampoRetornoSerasa subTipo = new CampoRetornoSerasa(4,2);
    public CampoRetornoSerasa dataCons = new CampoRetornoSerasa(6,8);
    public CampoRetornoSerasa nomeDaEmpresa = new CampoRetornoSerasa(14,69);
    private CampoRetornoSerasa filler = new CampoRetornoSerasa(83,32);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaI31002(String registro){
        tipoReg.valor = retornaValor(registro, tipoReg);
        subTipo.valor = retornaValor(registro, subTipo);
        dataCons.valor = retornaValor(registro, dataCons);
        nomeDaEmpresa.valor = retornaValor(registro, nomeDaEmpresa);
        filler.valor = retornaValor(registro, filler);
    }

}