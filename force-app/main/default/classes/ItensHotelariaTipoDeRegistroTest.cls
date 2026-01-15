@isTest
public class ItensHotelariaTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro(String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SobjectType = 'ItensHotelaria__c' AND DeveloperName =: developerName
        ];
    }

    @isTest
    public static void deveConterTiposDeRegistroValidos (){

        RecordType congelamentoVendas = obterTipoDeRegistro('CongelamentoVendas');
        System.assertEquals(ItensHotelariaTipoDeRegistro.CONGELAMENTO_VENDAS, congelamentoVendas.Id);
    }
}