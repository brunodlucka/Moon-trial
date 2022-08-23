public class ProtocoloB49C {

    private static  String NOVA_SENHA = '';
    private static  String PROTOCOLO = 'B49C';
    private static  String ESTACAO = '';
    public String NumDoc;
    private static  String TIPO_PESSOA = 'F';
    private static  String BASE_CONS = 'C+++++';
    private static  String MODALIDADE = 'FI';
    private static  String VLR_CONSUL = '';
    private static  String CENTRO_CUSTO = '';
    private static  String CODIFICADO = 'S';
    private static  String QTD_REG = '99';
    private static  String CONVERSA = 'S';
    private static  String FUNCAO = 'INI';
    private static  String TP_CONSULTA = 'A';
    private static  String ATUALIZA = 'N';
    private static  String IDENT_TERM = '';
    private static  String RESCLI = '';
    private static  String DELTS = '+';
    private static  String COBRA = '+';
    private static  String PASSA = '+';
    private static  String CONS_COLLEC = '++++++++++N';
    private static  String FILLER1 = '';
    private static  String CONSULTANTE = '';
    private static  String TRAILER = '';
    
    public ProtocoloB49C() {
        preencherCampos();
    }

    private void preencherCampos() {
         NOVA_SENHA = NOVA_SENHA.leftPad(8 , '+'); //tirar espaço para 8
         ESTACAO = ESTACAO.leftPad(6 , '+');
         VLR_CONSUL = VLR_CONSUL.leftPad(7 , '+');
         CENTRO_CUSTO = CENTRO_CUSTO.leftPad(12 , '+');
         IDENT_TERM = IDENT_TERM.leftPad(18, '+');
         RESCLI = RESCLI.leftPad(10 , '+');
         FILLER1 = FILLER1.leftPad(47, '+');
         CONSULTANTE = CONSULTANTE.leftPad(15 , '+');
         TRAILER = TRAILER.leftPad(234 , '+');
    }
    
    public String getNumDoc() {
        return NumDoc;
    }

    public void setNumDoc(String NumDoc){
        this.NumDoc = NumDoc.leftPad(15 ,'0');
    }

    public override String toString() {
        return    NOVA_SENHA + PROTOCOLO + ESTACAO + numDoc + TIPO_PESSOA + BASE_CONS
                + MODALIDADE + VLR_CONSUL + CENTRO_CUSTO + CODIFICADO + QTD_REG
                + CONVERSA + FUNCAO + TP_CONSULTA + ATUALIZA + IDENT_TERM
                + RESCLI + DELTS + COBRA + PASSA + CONS_COLLEC + FILLER1 + CONSULTANTE + TRAILER;
    }
}