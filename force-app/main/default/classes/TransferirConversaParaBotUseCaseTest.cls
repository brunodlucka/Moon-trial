@isTest
public class TransferirConversaParaBotUseCaseTest {

    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);

        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'AgentAuthenticate';
        request.Endpoint__c = '/agent/v1/authenticate';
        request.Content_Type__c = 'application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'SCRT';

        Request_Parameters__c request2 = new Request_Parameters__c();
        request2.Name = 'AgentConversationTransfer';
        request2.Endpoint__c = '/agent/v1/conversation/transfer';
        request2.Content_Type__c = 'application/json';
        request2.Method__c = 'POST';
        request2.TimeOut__c = 20000;
        request2.Named_Credential__c = 'SCRT';

        Request_Parameters__c request3 = new Request_Parameters__c();
        request3.Name = 'AgentConversationParticipant';
        request3.Endpoint__c = '/agent/v1/conversation/participant';
        request3.Content_Type__c = 'application/json';
        request3.Method__c = 'POST';
        request3.TimeOut__c = 20000;
        request3.Named_Credential__c = 'SCRT';

        insert new List<Request_Parameters__c> { request, request2, request3 };
    }

    @isTest
    public static void deveRealizarATransferenciaDaConversaComSucessoTest() {
        mockarApisDeAgente();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        MessagingSession ms = MessagingSessionTestFactory.criarRegistroDeMessagingSession();

        Test.startTest();
        TransferirConversaParaBotUseCase useCase = new TransferirConversaParaBotUseCase(ms.Id, 'conversationIdFake', conta.Id);
        Boolean retorno = useCase.executarTransferencia();
        Test.stopTest();

        MessagingSession sessaoAtualizada = [SELECT Id, Agente__c FROM MessagingSession LIMIT 1];

        Assert.isTrue(retorno, 'Deve retornar verdadeiro/sucesso');
        Assert.isNotNull(sessaoAtualizada.Agente__c);
    }

    @isTest
    public static void deveOcorrerErroNaTransferenciaDaConversaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        MessagingSession ms = MessagingSessionTestFactory.criarRegistroDeMessagingSession();

        Test.startTest();
        TransferirConversaParaBotUseCase useCase = new TransferirConversaParaBotUseCase(ms.Id, 'conversationIdFake', conta.Id);
        Boolean retorno = useCase.executarTransferencia();
        Test.stopTest();

        Assert.isFalse(retorno, 'Deve retornar falso/falha');
    }

    public static void mockarApisDeAgente() {
        MultiHttpCalloutMock multiMock = new MultiHttpCalloutMock();

        StaticResourceCalloutMock mockAuth = new StaticResourceCalloutMock();
        mockAuth.setStaticResource('AgentAuthenticateResource');
        mockAuth.setStatusCode(200);
        multiMock.addRequestMock('callout:SCRT/agent/v1/authenticate', mockAuth);

        StaticResourceCalloutMock mockTransfer = new StaticResourceCalloutMock();
        mockTransfer.setStaticResource('AgentConversationTransferResource');
        mockTransfer.setStatusCode(200);
        multiMock.addRequestMock('callout:SCRT/agent/v1/conversation/transfer', mockTransfer);

        StaticResourceCalloutMock mockParticipant = new StaticResourceCalloutMock();
        mockParticipant.setStaticResource('AgentConversationParticipantResource');
        mockParticipant.setStatusCode(200);
        multiMock.addRequestMock('callout:SCRT/agent/v1/conversation/participant', mockParticipant);

        Test.setMock(HttpCalloutMock.class, multiMock);           
    }
}