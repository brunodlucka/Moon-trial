@isTest
public class TransferirConversaParaBotControllerTest {

    @isTest
    public static void deveChamarUseCaseDeTransferenciaDeConversaIndependenteDoResultadoTest() {
        Account conta = TestUtils.criarConta(true);
        MessagingSession ms = MessagingSessionTestFactory.criarRegistroDeMessagingSession();

        Test.startTest();
        Boolean retorno = TransferirConversaParaBotController.realizarTransferenciaConversa(ms.Id, 'conversationIdFake', conta.Id);
        Test.stopTest();

        Assert.isNotNull(retorno, 'O retorno não pode ser nulo');
    }
}