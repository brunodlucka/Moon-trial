public class AmenidadeTipoDeRegistro {
    
    public static final Id HOTEL;
    public static final Id QUARTO;
    public static final Id HOTEL_NORMALIZADO;
    public static final Id QUARTO_NORMALIZADO;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Amenidade__c.getRecordTypeInfosByDeveloperName();

        HOTEL = tipoDeRegistroPorNome.get('Hotel').getRecordTypeId();
        QUARTO = tipoDeRegistroPorNome.get('Quarto').getRecordTypeId();
        HOTEL_NORMALIZADO = tipoDeRegistroPorNome.get('HotelNormalizado').getRecordTypeId();
        QUARTO_NORMALIZADO = tipoDeRegistroPorNome.get('QuartoNormalizado').getRecordTypeId();
    } 
}