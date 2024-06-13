@isTest
public class AtribuirLeadNaSessaoDoMsgUseCaseTest {
    
    @TestSetup
    static void makeData(){
        
        Lead lead = LeadTestFactory.criar(true);

        Task task = TaskTestFactory.criar(true);
        task.WhoId = lead.Id;
        update task;

    }

    @isTest
    public static void atribuirNovoProprietarioLeadTest(){

        List<MessagingSession> sessoesDoMessagingOrigemWhatsApp = new List<MessagingSession>();

        Lead lead = [SELECT Id, OwnerId FROM Lead LIMIT 1];

        MessagingSession session = new MessagingSession();
        session.LeadId = lead.Id;
        session.OwnerId = lead.OwnerId;
        sessoesDoMessagingOrigemWhatsApp.add(session);

        Test.startTest();
            AtribuirLeadNaSessaoDoMsgUseCase useCase = new AtribuirLeadNaSessaoDoMsgUseCase();
            useCase.atribuirNovoProprietarioLead(sessoesDoMessagingOrigemWhatsApp);
        Test.stopTest();

        String leadStatus = [SELECT Status FROM Lead LIMIT 1].Status;

        System.assertEquals('Contatado', leadStatus);

    }
}