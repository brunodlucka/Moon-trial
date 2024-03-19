@isTest
public class MessagingSessionRepositoryTest {

    @isTest
    public static void deveConsultarRepositorioDeSessaoDoMessagingTest() {
        MessagingSession ms = MessagingSessionTestFactory.criarRegistroDeMessagingSession();
        
        Test.startTest();
        MessagingSession result = new MessagingSessionRepository().obterSessaoDoMessagingPorId(ms.Id);
        Test.stopTest();

        Assert.isNotNull(result);
    }
}