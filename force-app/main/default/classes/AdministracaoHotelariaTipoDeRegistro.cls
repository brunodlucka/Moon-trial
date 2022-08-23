public class AdministracaoHotelariaTipoDeRegistro {
    public static final Id HOTEIS;
    public static final Id CIDADES;
    public static final Id PAISES;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Administracao_Hotelaria__c
            .getRecordTypeInfosByDeveloperName();

        HOTEIS = tipoDeRegistroPorNome.get('Hoteis').getRecordTypeId();
        CIDADES = tipoDeRegistroPorNome.get('Cidades').getRecordTypeId();
        PAISES = tipoDeRegistroPorNome.get('Paises').getRecordTypeId();
    }        
}