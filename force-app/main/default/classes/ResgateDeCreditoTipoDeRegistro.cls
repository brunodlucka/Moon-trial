public class ResgateDeCreditoTipoDeRegistro {

    public static final Id ABATIMENTO_MENSALIDADE;
    public static final Id ABATIMENTO_MENSALIDADE_ATUAL;
    public static final Id ABATIMENTO_MENSALIDADE_NOVO;
    public static final Id ABATIMENTO_MULTA;
    public static final Id ABATIMENTO_MULTA_CANCELAMENTO;
    public static final Id ABATIMENTO_DIARIAS_UTILIZADAS;
    public static final Id CONVERSAO;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Resgate_de_Credito__c.getRecordTypeInfosByDeveloperName();

        ABATIMENTO_MENSALIDADE = tipoDeRegistroPorNome.get('Abatimento_mensalidade').getRecordTypeId();
        ABATIMENTO_MULTA = tipoDeRegistroPorNome.get('Abatimento_multa').getRecordTypeId();
        ABATIMENTO_MENSALIDADE_ATUAL = tipoDeRegistroPorNome.get('Abatimento_mensalidade_atual').getRecordTypeId();
        ABATIMENTO_MENSALIDADE_NOVO = tipoDeRegistroPorNome.get('Abatimento_mensalidade_novo').getRecordTypeId();
        ABATIMENTO_MULTA_CANCELAMENTO = tipoDeRegistroPorNome.get('Abatimento_multa_cancelamento').getRecordTypeId();
        ABATIMENTO_DIARIAS_UTILIZADAS = tipoDeRegistroPorNome.get('Abatimento_diarias_utilizadas').getRecordTypeId();
        CONVERSAO = tipoDeRegistroPorNome.get('Conversao').getRecordTypeId();
    }
}