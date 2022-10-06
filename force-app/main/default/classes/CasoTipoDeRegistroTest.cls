@isTest
public class CasoTipoDeRegistroTest {
  private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Case' AND DeveloperName = :developerName
        ];
    }

    @IsTest
    public static void deveConterTiposDeRegistroValidos () {
        RecordType geral = obterTipoDeRegistro('Geral');     
        System.assertEquals(CasoTipoDeRegistro.GERAL, geral.Id);
    }
}