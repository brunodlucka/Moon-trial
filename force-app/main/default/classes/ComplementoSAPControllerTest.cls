@isTest
public class ComplementoSAPControllerTest {

    @isTest 
    public static void deveObterDocsTransacionaisSAPComSucessoTest() {
        Resgate__c resgate = new Resgate__c();
        insert resgate;
        
        Test.startTest();
        List<ComplementoSAP__b> retorno = ComplementoSAPController.obterDocsTransacionaisComplementoSAP(resgate.Id);
        Test.stopTest();

        System.assert(retorno.isEmpty());
    }

    @isTest
    public static void deveCriarRegistroComplementoSAPTest() {
        Resgate__c resgate = new Resgate__c();
        insert resgate;
        
        Test.startTest();
        Boolean retorno = ComplementoSAPController.precisaCriarRegistroComplementoSAP(resgate.Id, TipoDocumentoSAPPickListValues.PARCELA);
        Test.stopTest();

        System.assert(retorno);
    }
}