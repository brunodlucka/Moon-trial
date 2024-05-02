public class TarefaTipoDeRegistro {
    public static final Id GERAL;
    public static final Id CHAMADA;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName();

        GERAL = tipoDeRegistroPorNome.get('Geral').getRecordTypeId();
        CHAMADA = tipoDeRegistroPorNome.get('Chamada').getRecordTypeId();
    } 
}