@isTest
public class AgentWorkTriggerHandlerTest {
    
    @TestSetup
    static void makeData(){
        
        List<Id> userOmniLst = new List<Id>(); 
               
        User u = new User();
        u.Id = UserInfo.getUserId();
        
        ID servicepresenceId = [SELECT Id FROM ServicePresenceStatus LIMIT 1].Id;
        ID SChannelId = [SELECT Id FROM ServiceChannel LIMIT 1].Id;
        UserServicePresence usrpresense = new UserServicePresence();
        usrpresense.ServicePresenceStatusId = servicepresenceId;
        usrpresense.UserId = u.Id;

        PendingServiceRouting psr = new PendingServiceRouting();
        psr.CapacityWeight = 1;
        psr.ServiceChannelId = SChannelId;
        psr.RoutingType = 'QueueBased';
        
        Case caseRec = new Case();
        caseRec.Subject = 'TTB0333333';
        caseRec.Description = 'TTB0333333';
        caseRec.OwnerId = u.id;
        caseRec.Status = 'New';
        insert caseRec;

        Case caseRec2 = new Case();
        caseRec2.Subject = 'Teste';
        caseRec2.Description = 'Teste';
        caseRec2.OwnerId = u.id;
        caseRec2.Status = 'New';
        insert caseRec2;
                
        userOmniLst.add(u.id);
    }

    @isTest
    public static void testAgentWorkTrigger(){

        Case caseRec = [SELECT Id FROM Case LIMIT 1];
        ID SChannelId = [SELECT Id FROM ServiceChannel LIMIT 1].Id;

        User u = new User();
        u.Id = UserInfo.getUserId();

        AgentWork awork = new AgentWork();
        awork.WorkItemId = caseRec.Id;
        awork.ServiceChannelId = SChannelId;
        awork.UserId = u.id;
        awork.CapacityWeight = 2;
        
        Test.startTest();
        System.runAs(u){
            insert awork;
        }
        Test.stopTest();
    }

    @isTest
    public static void verificaOrigemClienteTest(){

        List<MessagingSession> sessoesDoMessaging = new List<MessagingSession>();
        MessagingSessionRepository messagingSessionRepo = new MessagingSessionRepository();

        List<Id> idTeste = new List<Id>{'0Mw000000000000000'};
        AgentWorkTriggerHandler handler = new AgentWorkTriggerHandler();
        handler.workItemIds = idTeste;
        handler.sessoesDoMessagingOrigemWhatsApp = sessoesDoMessaging;
        handler.messagingSessionRepo = messagingSessionRepo;

        Test.startTest();
            handler.verificaOrigemCliente();
        Test.stopTest();

    }

}