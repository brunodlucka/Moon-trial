@isTest
public class FilaRepositoryTest {

    @isTest
    public static void deveConsultarRepositorioDeFilaInformandoONomeDaFilaComSucessoTest() {
        Test.startTest();
        QueueSobject queue = new FilaRepository().obterFila('Fila Cobrança');
        Test.stopTest();

        System.assert(queue != null);
    }

    @isTest
    public static void deveConsultarRepositorioDeFilaInformandoONomeDaFilaAtreladoAoObjetoSessaoDoMessagingComSucessoTest() {
        Test.startTest();
        QueueSobject queue = new FilaRepository().obterFilaMessagingSession('Chat - Vendas');
        Test.stopTest();

        System.assert(queue != null);
    }

    @isTest
    public static void deveConsultarRepositorioDeFilaInformandoONomeDaFilaEONomeDoObjetoComSucessoTest() {
        Test.startTest();
        QueueSobject queue = new FilaRepository().obterFila('Fila Cobrança', 'Case');
        Test.stopTest();

        System.assert(queue != null);
    }
}