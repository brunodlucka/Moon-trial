public class ContatoTipoDeRegistro {
    public static final Id DEPENDENTE;
    public static final Id PRINCIPAL;

     static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Contact
            .getRecordTypeInfosByDeveloperName();

        DEPENDENTE = tipoDeRegistroPorNome.get('Dependente').getRecordTypeId();
        PRINCIPAL = tipoDeRegistroPorNome.get('Principal').getRecordTypeId();
    }
}