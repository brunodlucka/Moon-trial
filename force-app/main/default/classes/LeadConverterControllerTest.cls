@isTest
public class LeadConverterControllerTest {
    @isTest
    public static void deveConverterLeadEmOportunidadeContaEContatoComSucessoTest() {
        Lead lead = LeadTestFactory.criar(false);
        lead.MobilePhone = '11987875454';
        lead.Email = 'test@lead.com';
        lead.CPF__c = '15443776223';
        lead.LeadSource = 'Manual';
        lead.FirstName = 'Mock FirstName';
        lead.DetalhamentoOrigem__c = 'Ligação receptiva';
        insert lead;

        Lead leadCriado = LeadTestFactory.obterPrimeiro();

        LeadConverterController.FlowInputs input = new LeadConverterController.FlowInputs();
        input.lead = leadCriado;

        Test.startTest();
        LeadConverterController.converterLead(new List<LeadConverterController.FlowInputs> { input });
        Test.stopTest();

        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Lead leadConvertido = LeadTestFactory.obterPrimeiro();

        Assert.isNotNull(contato.LeadSource);
        Assert.isNotNull(conta);
        Assert.isNotNull(opp.Lead__c);
        System.assertEquals(LeadPickListsValues.STATUS_FECHADO_CONVERTIDO, leadConvertido.Status);
    }

    @isTest
    public static void deveFalharConversaoDoLeadParaOportunidadeContaEContatoTest() {
        Lead lead = LeadTestFactory.criar(false);
        lead.MobilePhone = '11987875454';
        lead.Email = 'test@lead.com';
        lead.CPF__c = '15443776223';
        // dessa forma vai falhar por causa do produto de interesse da Opp
        lead.LeadSource = 'Telefone'; 
        insert lead;

        Lead leadCriado = LeadTestFactory.obterPrimeiro();

        LeadConverterController.FlowInputs input = new LeadConverterController.FlowInputs();
        input.lead = leadCriado;

        Test.startTest();
        List<String> retornoErroConversao = LeadConverterController.converterLead(new List<LeadConverterController.FlowInputs> { input });
        Test.stopTest();

        List<Opportunity> opp = [SELECT Id FROM Opportunity LIMIT 1];

        Assert.isTrue(opp.isEmpty());
        Assert.isFalse(retornoErroConversao.isEmpty());
    }
}