@isTest
public class ResgateCanceladoRepositoryTest {
    
    @isTest
    public static void deveRealizarChamadaNoRepositoryTest() {
        Resgate__c resgate = new Resgate__c();
        insert resgate;

        ResgateCanceladoRepository repo = new ResgateCanceladoRepository();

        // Test.startTest();
        // List<ResgateCancelado__b> lista = repo.retornaRegistrosResgateCancelado(resgate.Id);
        // Test.stopTest();

        // System.debug(lista);
    }
}