@isTest
public class TransferirConversaParaBotControllerTest {

    @isTest
    public static void deveChamarUseCaseDeTransferenciaDeConversaIndependenteDoResultadoTest() {
        MessagingSession ms = MessagingSessionTestFactory.criarRegistroDeMessagingSession();

        Test.startTest();
        Boolean retorno = TransferirConversaParaBotController.realizarTransferenciaConversa(ms.Id, 'conversationIdFake');
        Test.stopTest();

        Assert.isNotNull(retorno, 'O retorno não pode ser nulo');
    }
}