@isTest
public class MessagingSessionRepositoryTest {

    @isTest
    public static void deveConsultarRepositorioDeSessaoDoMessagingTest() {
        List<sObject> sessaoDoMessagingList = Test.loadData(MessagingSession.getSObjectType(), 'CSVMessagingSessionMock');
        MessagingSession ms = (MessagingSession) sessaoDoMessagingList[0];
        
        Test.startTest();
        MessagingSession result = new MessagingSessionRepository().obterSessaoDoMessagingPorId(ms.Id);
        Test.stopTest();

        Assert.isNotNull(result);
    }
}