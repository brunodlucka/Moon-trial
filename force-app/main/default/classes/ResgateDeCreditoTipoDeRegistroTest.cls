@isTest
public class ResgateDeCreditoTipoDeRegistroTest {
       
    private static RecordType obterTipoDeRegistro(String developerName) {
        return [
            SELECT Id FROM RecordType WHERE SobjectType = 'Resgate_de_Credito__c' AND DeveloperName =: developerName
        ];
    }

    @isTest
    public static void deveConterTiposDeRegistroValidos() {
        RecordType abatimentoMensalidade = obterTipoDeRegistro('Abatimento_mensalidade');
        RecordType abatimentoMulta = obterTipoDeRegistro('Abatimento_multa');

        System.assertEquals(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE, abatimentoMensalidade.Id);
        System.assertEquals(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA, abatimentoMulta.Id);
    }
}