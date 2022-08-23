public class T999 {
    
    public final Integer TAMANHO = 115;

    private CampoRetornoSerasa tipoReg = new CampoRetornoSerasa(0,4);
    private CampoRetornoSerasa codigo = new CampoRetornoSerasa(4,3);
    private CampoRetornoSerasa mensagem = new CampoRetornoSerasa(7,70);
    private CampoRetornoSerasa filler = new CampoRetornoSerasa(77,38);

    public static String retornaValor(String registro, CampoRetornoSerasa campo){
        return registro.substring(campo.inicial, campo.bytes + campo.inicial); 
        //return registro.substring(campo.getInicial(), campo.getBytes() + campo.getInicial());
    }

    public void populaT999(String registro){
        tipoReg.valor = retornaValor(registro, tipoReg);
        codigo.valor = retornaValor(registro, codigo);
        mensagem.valor = retornaValor(registro, mensagem);
        filler.valor = retornaValor(registro, filler);
    }

}