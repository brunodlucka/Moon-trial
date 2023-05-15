@isTest
public class ContatoTipoDeRegistroTest {
    private static RecordType obterTipoDeRegistro (String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SObjectType = 'Contact' AND DeveloperName = :developerName
        ];
    }

    @IsTest
    public static void deveConterTiposDeRegistroValidos () {
        RecordType principal = obterTipoDeRegistro('Principal');
        RecordType dependente = obterTipoDeRegistro('Dependente');

        System.assertEquals(ContatoTipoDeRegistro.PRINCIPAL, principal.Id);
        System.assertEquals(ContatoTipoDeRegistro.DEPENDENTE, dependente.Id);
    }
}