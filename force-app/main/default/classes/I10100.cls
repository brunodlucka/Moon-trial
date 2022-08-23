public class I10100 {
    public  final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    private CampoRetornoSerasa subTipo = new CampoRetornoSerasa(4,2);
    public CampoRetornoSerasa nomeMae = new CampoRetornoSerasa(6,60);
    private CampoRetornoSerasa filler = new CampoRetornoSerasa(66,49);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaI10100(String registro) {
        tipoReg.valor = retornaValor(registro, tipoReg);
        subTipo.valor = retornaValor(registro, subTipo);
        nomeMae.valor = retornaValor(registro, nomeMae);
        filler.valor = retornaValor(registro, filler);
    }

}