public class ItemDeResgateTipoDeRegistro {
    public static final Id HOTEL_RESERVA_CLUBE_MONTREAL;

     static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Item_de_Resgate__c
            .getRecordTypeInfosByDeveloperName();

        HOTEL_RESERVA_CLUBE_MONTREAL = tipoDeRegistroPorNome.get('Hotel_Reserva_Clube_Montreal').getRecordTypeId();
    }
}