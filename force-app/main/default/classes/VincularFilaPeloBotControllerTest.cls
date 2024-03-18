@isTest
public class VincularFilaPeloBotControllerTest {

    @isTest
    public static void deveVincularFilaDoChatASessaoDoMessagingComSucesso() {
        List<sObject> sessaoDoMessagingList = Test.loadData(MessagingSession.getSObjectType(), 'CSVMessagingSessionMock');
        MessagingSession ms = (MessagingSession) sessaoDoMessagingList[0];

        VincularFilaPeloBotController.BotInputs input = new VincularFilaPeloBotController.BotInputs();
        input.messagingSessionId = ms.Id;
        input.nomeFila = 'Chat - Vendas';

        Test.startTest();
        VincularFilaPeloBotController.executar(new List<VincularFilaPeloBotController.BotInputs> { input });
        Test.stopTest();

        MessagingSession result = [SELECT Id, IdFila__c FROM MessagingSession LIMIT 1];

        Assert.isNotNull(result, 'Deve retornar uma Sessão do Messaging');
        Assert.isNotNull(result.IdFila__c, 'A Sessão do Messaging deve conter uma fila atrelada');
    }

    @isTest
    public static void deveOcorrerErroNaVinculacaoDaFilaInvalidaNaSessaoDoMessagingTest() {
        List<sObject> sessaoDoMessagingList = Test.loadData(MessagingSession.getSObjectType(), 'CSVMessagingSessionMock');
        MessagingSession ms = (MessagingSession) sessaoDoMessagingList[0];

        VincularFilaPeloBotController.BotInputs input = new VincularFilaPeloBotController.BotInputs();
        input.messagingSessionId = ms.Id;
        input.nomeFila = 'Fila Inválida';

        Test.startTest();
        VincularFilaPeloBotController.executar(new List<VincularFilaPeloBotController.BotInputs> { input });
        Test.stopTest();

        MessagingSession result = [SELECT Id, IdFila__c FROM MessagingSession LIMIT 1];

        Assert.isNotNull(result, 'Deve retornar uma Sessão do Messaging');
        Assert.isNull(result.IdFila__c, 'A Sessão do Messaging não deve possuir fila atrelada');
    }
}