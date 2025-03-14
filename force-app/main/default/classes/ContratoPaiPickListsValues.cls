public class ContratoPaiPickListsValues {

    public static final String BANCO_DO_BRASIL = 'banco_do_brasil';
    public static final String SANTANDER = 'santander';
    public static final String BANCO_DE_BRASILIA = 'banco_de_brasilia';
    public static final String CAIXA = 'caixa';
    public static final String BRADESCO = 'bradesco';
    public static final String ITAU = 'itau';
    public static final String CARTAO_CREDITO = 'Cartão de Crédito';
    public static final String DEBITO_CONTA = 'Débito em Conta';
    public static final String BOLETO = 'Boleto';
    public static final String PIX = 'PIX';

    // Status__c
    public static final String ATIVO = 'Ativo';
    public static final String INATIVO = 'Inativo';
    public static final String CANCELADO = 'Cancelado';
    // Status__c

    // Carencia__c
    public static final String UMA_PARCELA = '1 Parcela';
    public static final String TRES_PARCELA = '3 Parcelas';
    // Carencia__c

    public static String getCodigoOperacao(String tipoOperacao, String banco){
        Map<String,String> codigos = new Map<String,String>();
        codigos.put(ITAU, '341-DA-240');
        codigos.put(BRADESCO, '237-DA-150');
        codigos.put(CAIXA, '104-150-DA');
        codigos.put(BANCO_DE_BRASILIA, '070-DA-BRB');
        codigos.put(SANTANDER, 'FEB-150-DA');
        codigos.put(BANCO_DO_BRASIL, '001-150-DA');
        codigos.put(CARTAO_CREDITO, 'CIELO');
        codigos.put(BOLETO, '033-101-240');

        if(tipoOperacao == BOLETO || tipoOperacao == CARTAO_CREDITO)
            return codigos.get(tipoOperacao);
        else {
            return codigos.get(banco);
        }
    }
}