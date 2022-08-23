@isTest
public class HospedeTipoDeRegistroTest {
	private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Hospede__c' AND DeveloperName = :developerName
        ];
    }
   
    @IsTest
    public static void deveConterTiposDeRegistroReserva () {
        RecordType reserva = obterTipoDeRegistro('Reserva');

        System.assertEquals(HospedeTipoDeRegistro.RESERVA, reserva.Id);
    }
    
    @IsTest
    public static void deveConterTiposDeRegistroConversao () {
		RecordType conversao = obterTipoDeRegistro('Conversao');

        System.assertEquals(HospedeTipoDeRegistro.CONVERSAO, conversao.Id);
    }  

}