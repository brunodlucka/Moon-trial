@isTest
public class TarefaTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro(String developerName) {
        return [SELECT Id FROM RecordType WHERE SObjectType = 'Task' 
                AND DeveloperName = :developerName];
    }

    @isTest
    public static void deveRetornarOsRecordTypesComSucessoTest() {
        System.assertEquals(TarefaTipoDeRegistro.CHAMADA, obterTipoDeRegistro('Chamada').Id);
        System.assertEquals(TarefaTipoDeRegistro.GERAL, obterTipoDeRegistro('Geral').Id);
    }
}