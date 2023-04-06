@isTest
public class ItemDeResgateTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Item_de_Resgate__c' AND DeveloperName = :developerName
        ];
    }

    @IsTest
    public static void deveConterTiposDeRegistroValidos () {
        RecordType reservaClubeMontreal = obterTipoDeRegistro('Hotel_Reserva_Clube_Montreal');

        System.assertEquals(ItemDeResgateTipoDeRegistro.HOTEL_RESERVA_CLUBE_MONTREAL, reservaClubeMontreal.Id);
    }
}