public class AdministracaoHotelariaTipoDeRegistro {
    public static final Id HOTEIS;
    public static final Id BAIRROS;
    public static final Id CIDADES;
    public static final Id ESTADOS; //Kaiser - OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
    public static final Id PAISES;

    static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Administracao_Hotelaria__c
            .getRecordTypeInfosByDeveloperName();

        HOTEIS = tipoDeRegistroPorNome.get('Hoteis').getRecordTypeId();
        BAIRROS = tipoDeRegistroPorNome.get('Bairros').getRecordTypeId();
        CIDADES = tipoDeRegistroPorNome.get('Cidades').getRecordTypeId();
        ESTADOS = tipoDeRegistroPorNome.get('Estados').getRecordTypeId();  //Kaiser - OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
        PAISES = tipoDeRegistroPorNome.get('Paises').getRecordTypeId();
    }        
}