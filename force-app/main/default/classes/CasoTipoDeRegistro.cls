public class CasoTipoDeRegistro {
	public static final Id GERAL;
	public static final Id RETENCAO;

     static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Case
            .getRecordTypeInfosByDeveloperName();

        GERAL = tipoDeRegistroPorNome.get('Geral').getRecordTypeId();
        RETENCAO = tipoDeRegistroPorNome.get('Retencao').getRecordTypeId();
    } 
}