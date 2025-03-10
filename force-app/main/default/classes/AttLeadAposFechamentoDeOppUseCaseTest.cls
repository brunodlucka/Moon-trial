@isTest
public class AttLeadAposFechamentoDeOppUseCaseTest {

    @TestSetup
    static void makeData() {

        TriggerFlow__c opportunidadeTrigger = new TriggerFlow__c();
        opportunidadeTrigger.Oportunidade_Trigger__c = true;        
        insert opportunidadeTrigger;

        Lead lead = LeadTestFactory.criar(false);
        lead.MobilePhone = '41988887777';
        insert lead;

        Lead leadCriado = LeadTestFactory.obterPrimeiro();

        LeadConverterController.FlowInputs input = new LeadConverterController.FlowInputs();
        input.lead = leadCriado;

        LeadConverterController.converterLead(new List<LeadConverterController.FlowInputs> { input });
    }

    @isTest
    public static void atualizarLeadsTest() {

        List<Opportunity> oppList = [SELECT Id, StageName, Lead__c, Lead__r.Id FROM Opportunity LIMIT 1];

        Test.startTest();
        oppList[0].StageName = OpportunityPickListsValues.FECHADOGANHO;
        update oppList;
        Test.stopTest();        

        Lead lead = [SELECT Id, Status FROM Lead WHERE Id =: oppList[0].Lead__r.Id];

        Assert.areEqual(LeadPickListsValues.STATUS_FECHADO_CONVERTIDO, lead.Status);
    }
}