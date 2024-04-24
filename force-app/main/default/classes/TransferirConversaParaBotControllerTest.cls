@isTest
public class TransferirConversaParaBotControllerTest {

    @isTest
    public static void deveChamarUseCaseDeTransferenciaDeConversaIndependenteDoResultadoTest() {
        Account conta = TestUtils.criarConta(true);

        Test.startTest();
        Boolean retorno = TransferirConversaParaBotController.realizarTransferenciaConversa('conversationIdFake', conta.Id);
        Test.stopTest();

        Assert.isNotNull(retorno, 'O retorno não pode ser nulo');
    }
}