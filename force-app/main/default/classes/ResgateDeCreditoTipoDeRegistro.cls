public class ResgateDeCreditoTipoDeRegistro {

    public static final Id ABATIMENTO_MENSALIDADE;
    public static final Id ABATIMENTO_MULTA;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Resgate_de_Credito__c.getRecordTypeInfosByDeveloperName();

        ABATIMENTO_MENSALIDADE = tipoDeRegistroPorNome.get('Abatimento_mensalidade').getRecordTypeId();
        ABATIMENTO_MULTA = tipoDeRegistroPorNome.get('Abatimento_multa').getRecordTypeId();
    }
}