public class OportunidadeTipoDeRegistro {
    public static final Id PADRAO;

    static {
       Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Opportunity
           .getRecordTypeInfosByDeveloperName();

       PADRAO = tipoDeRegistroPorNome.get('Padrao').getRecordTypeId();
   }
}