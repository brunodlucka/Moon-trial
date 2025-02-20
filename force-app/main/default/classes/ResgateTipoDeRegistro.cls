public class ResgateTipoDeRegistro {
    public static final Id CONVERSAO;
    public static final Id DESCONTO_MENSALIDADE;
    public static final Id RESERVA;
    public static final Id RESSARCIMENTO;
    public static final Id ABATIMENTO_FATURAS;
    public static final Id CONSUMO_CREDITO;
    public static final Id REGISTROS_EXPIRADOS;

     static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Resgate__c
            .getRecordTypeInfosByDeveloperName();

        CONVERSAO = tipoDeRegistroPorNome.get('Conversao').getRecordTypeId();
        DESCONTO_MENSALIDADE = tipoDeRegistroPorNome.get('Desconto_em_Mensalidade').getRecordTypeId();
        RESERVA = tipoDeRegistroPorNome.get('Reserva_Clube_Montreal').getRecordTypeId();
        RESSARCIMENTO = tipoDeRegistroPorNome.get('Ressarcimento').getRecordTypeId();
        ABATIMENTO_FATURAS = tipoDeRegistroPorNome.get('Abatimento_Faturas').getRecordTypeId();
        CONSUMO_CREDITO = tipoDeRegistroPorNome.get('Consumo_credito').getRecordTypeId();
        REGISTROS_EXPIRADOS = tipoDeRegistroPorNome.get('RegistrosExpirados').getRecordTypeId();
    } 
}