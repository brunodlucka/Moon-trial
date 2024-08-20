@IsTest
public class AdministracaoHotelariaTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Administracao_Hotelaria__c' AND DeveloperName = :developerName
        ];
    }

    @IsTest
    public static void deveConterTiposDeRegistroValidos () {
        RecordType hoteis = obterTipoDeRegistro('Hoteis');
        RecordType bairros = obterTipoDeRegistro('Bairros');
        RecordType cidades = obterTipoDeRegistro('Cidades');
        RecordType estados = obterTipoDeRegistro('Estados');
        RecordType paises = obterTipoDeRegistro('Paises');

        System.assertEquals(AdministracaoHotelariaTipoDeRegistro.HOTEIS, hoteis.Id);
        System.assertEquals(AdministracaoHotelariaTipoDeRegistro.BAIRROS, bairros.Id);
        System.assertEquals(AdministracaoHotelariaTipoDeRegistro.CIDADES, cidades.Id);
        System.assertEquals(AdministracaoHotelariaTipoDeRegistro.estados, estados.Id);
        System.assertEquals(AdministracaoHotelariaTipoDeRegistro.PAISES, paises.Id);
    }
}