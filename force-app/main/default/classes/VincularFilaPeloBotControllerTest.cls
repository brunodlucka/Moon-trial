@isTest
public class VincularFilaPeloBotControllerTest {

    @isTest
    public static void deveVincularFilaDoChatASessaoDoMessagingComSucesso() {
        MessagingSession ms = MessagingSessionTestFactory.criarRegistroDeMessagingSession();

        VincularFilaPeloBotController.BotInputs input = new VincularFilaPeloBotController.BotInputs();
        input.messagingSessionId = ms.Id;
        input.nomeFila = 'Chat - Vendas';

        Test.startTest();
        VincularFilaPeloBotController.executar(new List<VincularFilaPeloBotController.BotInputs> { input });
        Test.stopTest();

        MessagingSession result = [SELECT Id, IdFila__c FROM MessagingSession WHERE Id =: ms.Id LIMIT 1];

        Assert.isNotNull(result, 'Deve retornar uma Sessão do Messaging');
        Assert.isNotNull(result.IdFila__c, 'A Sessão do Messaging deve conter uma fila atrelada');
    }

    @isTest
    public static void deveOcorrerErroNaVinculacaoDaFilaInvalidaNaSessaoDoMessagingTest() {
        MessagingSession ms = MessagingSessionTestFactory.criarRegistroDeMessagingSession();

        VincularFilaPeloBotController.BotInputs input = new VincularFilaPeloBotController.BotInputs();
        input.messagingSessionId = ms.Id;
        input.nomeFila = 'Fila Inválida';

        Test.startTest();
        VincularFilaPeloBotController.executar(new List<VincularFilaPeloBotController.BotInputs> { input });
        Test.stopTest();

        MessagingSession result = [SELECT Id, IdFila__c FROM MessagingSession WHERE Id =: ms.Id LIMIT 1];

        Assert.isNotNull(result, 'Deve retornar uma Sessão do Messaging');
        Assert.isNull(result.IdFila__c, 'A Sessão do Messaging não deve possuir fila atrelada');
    }
}