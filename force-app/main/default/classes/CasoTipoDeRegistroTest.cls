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
        RecordType retencao = obterTipoDeRegistro('Retencao');

        System.assertEquals(CasoTipoDeRegistro.GERAL, geral.Id);
        System.assertEquals(CasoTipoDeRegistro.RETENCAO, retencao.Id);
    }
}