@isTest
public class OportunidadeTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Opportunity' AND DeveloperName = :developerName
        ];
    }

    @IsTest
    public static void deveConterTiposDeRegistroValidos () {
        RecordType padrao = obterTipoDeRegistro('Padrao');

        System.assertEquals(OportunidadeTipoDeRegistro.PADRAO, padrao.Id);
    }
}