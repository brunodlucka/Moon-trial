public class VindiUtils {
	public static final string ITAU = 'itau';
    public static final string BANCO_DO_BRASIL = 'banco_do_brasil';
    public static final string SANTANDER = 'santander';
    public static final string BRADESCO = 'bradesco';
    public static final string CAIXA = 'caixa';
    public static final string BANCO_DE_BRASILIA = 'banco_de_brasilia';

    public static final string ITAU_CODE = 'bank_debit_itau';
    public static final string BANCO_DO_BRASIL_CODE = 'bank_debit_bb';
    public static final string SANTANDER_CODE = 'bank_debit_Santander';
    public static final string BRADESCO_CODE = 'bank_debit_bradesco';
    public static final string CAIXA_CODE = 'bank_debit_caixa';
    public static final string BANCO_DE_BRASILIA_CODE = 'bank_debit_brasilia';

    public static final string CARTAO_CREDITO_CODE = 'credit_card';
    public static final string BOLETO_CODE = 'bank_slip';
<<<<<<< HEAD
    public static final String PIX_CODE = 'pix';
    public static final String CASH_CODE = 'cash';
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

    public static final string PaymentTypeBankDebit ='PaymentMethod::BankDebit';
    public static final string PaymentTypeCreditCard ='PaymentMethod::CreditCard';
    public static final string PaymentTypeBankSlip ='PaymentMethod::BankSlip';
    public static final string PaymentTypeOnlineBankSlip ='PaymentMethod::OnlineBankSlip';

    public static final Map<String, String> paymentMethodsCode = new Map<String, String> {
        	ITAU => ITAU_CODE,
        	BANCO_DO_BRASIL => BANCO_DO_BRASIL_CODE,
            SANTANDER => SANTANDER_CODE,
            BRADESCO => BRADESCO_CODE,
            CAIXA => CAIXA_CODE,
            BANCO_DE_BRASILIA => BANCO_DE_BRASILIA_CODE
    };


        public static string obterPaymentMethodsCodeDo(String banco) {
            if(!paymentMethodsCode.containsKey(banco)) {throw new GenericException('Não há código bancário para o banco:' + banco);}
            return paymentMethodsCode.get(banco);
        }
}