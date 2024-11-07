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
        RecordType hotelNormalizado = obterTipoDeRegistro('HotelNormalizado');
        RecordType quartoNormalizado = obterTipoDeRegistro('QuartoNormalizado');

        System.assertEquals(AmenidadeTipoDeRegistro.HOTEL, hotel.Id);
        System.assertEquals(AmenidadeTipoDeRegistro.QUARTO, quarto.Id);
        System.assertEquals(AmenidadeTipoDeRegistro.HOTEL_NORMALIZADO, hotelNormalizado.Id);
        System.assertEquals(AmenidadeTipoDeRegistro.QUARTO_NORMALIZADO, quartoNormalizado.Id);
    }
}