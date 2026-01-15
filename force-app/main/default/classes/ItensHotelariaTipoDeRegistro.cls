public class ItensHotelariaTipoDeRegistro {
    public static final Id CONGELAMENTO_VENDAS;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.ItensHotelaria__c.getRecordTypeInfosByDeveloperName();
        CONGELAMENTO_VENDAS = tipoDeRegistroPorNome.get('CongelamentoVendas').getRecordTypeId();
    } 
}