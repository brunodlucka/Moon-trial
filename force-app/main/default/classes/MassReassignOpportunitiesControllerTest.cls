@isTest
public class MassReassignOpportunitiesControllerTest {

    @isTest 
    public static void massReassignOppControllerTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opp = TestUtils.criarOportunidade(conta, contato, 'Cartão de Crédito', false);
        opp.CloseDate = System.today()+1;
        insert opp;
		
		MassReassignOpportunitiesController controller = new MassReassignOpportunitiesController();
		controller.refreshOptyList();
		controller.filterId = controller.listviewoptions[1].getValue();
		controller.refreshOptyList();
		controller.searchRecord.StageName = 'Oportunidade Nova';
		controller.helperRecord.ClosedDate_From__c = System.today();
		controller.helperRecord.ClosedDate_To__c = System.today()+2;
		controller.helperRecord.From__c = System.today();
		controller.helperRecord.To__c = System.today()+1;
		controller.searchRecord.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO;
		controller.refreshOptyListBySearch();
		
		System.assert(controller.optyList.size()>0);
		
		controller.optyList[0].selected = true;
		controller.helperRecord.Assign_to__c = UserInfo.getUserId();
		controller.Assign();
    }
}