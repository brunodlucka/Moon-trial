@isTest
public class AmenidadeTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Amenidade__c' AND DeveloperName = :developerName
        ];
    }

    @IsTest
    public static void deveConterTiposDeRegistroValidos () {
        RecordType hotel = obterTipoDeRegistro('Hotel');
        RecordType quarto = obterTipoDeRegistro('Quarto');

        System.assertEquals(AmenidadeTipoDeRegistro.HOTEL, hotel.Id);
        System.assertEquals(AmenidadeTipoDeRegistro.QUARTO, quarto.Id);
    }
}