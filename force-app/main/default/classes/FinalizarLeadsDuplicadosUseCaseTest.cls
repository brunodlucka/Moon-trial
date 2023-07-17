@isTest
public class FinalizarLeadsDuplicadosUseCaseTest {

    @isTest static void deveFinalizarLeadsAbertosQuandoInsereOportunidadeDoSite() {

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;

        String email = 'andrepereira@viagensmontreal.com';

        Account acc = TestUtils.criarConta(true, email);
        Contact contato = TestUtils.criarContato(acc, true);

        Opportunity opp = new Opportunity();
        opp.AccountId = acc.Id;
        opp.ContactId = contato.Id;
        opp.Name = 'Test Opp';
        opp.Origem_da_Oportunidade__c = OpportunityPickListsValues.SITE;
        opp.Produto_de_Interesse__c = 'Plano Básico';
        opp.CloseDate = Date.today().addMonths(12);
        opp.StageName = 'Oportunidade Nova';
        opp.Bypass_Validacao__c = true;
        opp.Forma_de_Pagamento__c = OpportunityPickListsValues.CARTAO_CREDITO;
        insert opp;

        Lead lead = new Lead();
        lead.Status = LeadPickListsValues.STATUS_ABERTO;
        lead.Email = email;
        lead.FirstName = 'Teste';
        lead.LastName = 'Ultimo nome';
        lead.Company = 'Montreal';
        insert lead;

        Opportunity opportunity = [SELECT 
            Id, 
            Name
        FROM Opportunity LIMIT 1];

        Test.startTest();
        opportunity.Name = 'Teste';
        update opportunity;
        Test.stopTest();


        Lead leadRetornado = [SELECT
                            Status,
                            Motivo_do_Insucesso__c
                        FROM Lead LIMIT 1];

        System.assertEquals(LeadPickListsValues.STATUS_FECHADO_NAO_CONVERTIDO, leadRetornado.Status);
        System.assertEquals(LeadPickListsValues.MOTIVO_INSUCESSO_OPORTUNIDADE_CRIADA_SITE, leadRetornado.Motivo_do_Insucesso__c);
    }

}