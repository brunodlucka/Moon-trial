@isTest
public class FilaRepositoryTest {

    @isTest
    public static void deveConsultarRepositorioDeFilaInformandoONomeDaFilaComSucessoTest() {
        Test.startTest();
        QueueSobject queue = new FilaRepository().obterFila('Fila Cobrança');
        Test.stopTest();

        System.assert(queue != null);
    }
}