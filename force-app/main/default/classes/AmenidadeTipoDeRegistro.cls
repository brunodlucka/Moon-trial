public class AmenidadeTipoDeRegistro {
    
    public static final Id HOTEL;
    public static final Id QUARTO;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Amenidade__c.getRecordTypeInfosByDeveloperName();

        HOTEL = tipoDeRegistroPorNome.get('Hotel').getRecordTypeId();
        QUARTO = tipoDeRegistroPorNome.get('Quarto').getRecordTypeId();
    } 
}