public class CasoTipoDeRegistro {
	public static final Id GERAL;
     static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Case
            .getRecordTypeInfosByDeveloperName();

        GERAL = tipoDeRegistroPorNome.get('Geral').getRecordTypeId();
    }        
}