public class HospedeTipoDeRegistro {

    public static final Id RESERVA;
    public static final Id CONVERSAO;    

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Hospede__c
            .getRecordTypeInfosByDeveloperName();

        RESERVA   = tipoDeRegistroPorNome.get('Reserva').getRecordTypeId();
        CONVERSAO = tipoDeRegistroPorNome.get('Conversao').getRecordTypeId();
    }        
}