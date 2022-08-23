public class P002 {
    
    private static String TIPO_REG = 'P002';
    private static String COD1 = 'RSPU'; //dúvida se é sempre RSPU
    private static String CHAVE1 = '';
    private static String COD2 = '';
    private static String CHAVE2 = '';
    private static String COD3 = '';
    private static String CHAVE3 = '';
    private static String COD4 = '';
    private static String CHAVE4 = '';
    private static String FILLER2 = '';
    private static String I001 = 'I00100DSSSRSCPN00000000000000NN00NNN++++++++++NNNNNN+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++T999';

    public P002() {
        preencherCampos();
    }

    private void preencherCampos() {
         CHAVE1 = CHAVE1.leftPad(21, '+');
         COD2 = COD2.leftPad(4 , '+');
         CHAVE2 = CHAVE2.leftPad(21, '+');
         COD3 = COD3.leftPad(4 , '+');
         CHAVE3 = CHAVE3.leftPad(21, '+');
         COD4 = COD4.leftPad(4 , '+');
         CHAVE4 = CHAVE4.leftPad(21, '+');
         FILLER2 = FILLER2.leftPad(11, '+');
    }

    public override String toString() {
        return TIPO_REG + COD1 + CHAVE1 + COD2 + CHAVE2 + COD3 + CHAVE3 + COD4 + CHAVE4 + FILLER2 + I001;
    }
}