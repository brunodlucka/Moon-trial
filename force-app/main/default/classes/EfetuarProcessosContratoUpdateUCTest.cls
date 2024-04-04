/**
 * @Author: Bruno Pereira
 * @Descrição: Classe de Test que passa pelo ContractTrigger, ContractTriggerHandler, EfetuarProcessosContratoUpdateUSeCase
 * @Data: 27/04/2022
 */
@isTest
public class EfetuarProcessosContratoUpdateUCTest {
    public Static final String CARTAO_DE_CREDITO = OpportunityPickListsValues.CARTAO_CREDITO;
	public Static final String RENOVACAO = OpportunityPickListsValues.RENOVACAO;
    public Static final String CANCELADO = ContratoFilhoPickListsValues.CANCELADO;
    public Static final String ATIVO = ContratoFilhoPickListsValues.ATIVO;
    public Static final String EM_RENOVACAO = OpportunityPickListsValues.EM_RENOVACAO;
    public Static final String FECHADOPERDIDO = OpportunityPickListsValues.FECHADOPERDIDO;
    public Static final String FECHADOGANHO = OpportunityPickListsValues.FECHADOGANHO;
    
    @testSetup
    static void setup(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c cp = TestUtils.criarContratoPai(conta, true);
		TriggerFlow__c tf = new TriggerFlow__c();
      				   tf.Contrato_Trigger__c = true;
		insert tf;
		
        Opportunity optAdesao = TestUtils.criarOportunidade(conta, contato, CARTAO_DE_CREDITO, true);
        optAdesao.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update optAdesao;

        Opportunity optRenovacao = TestUtils.criarOportunidade(conta, contato, CARTAO_DE_CREDITO, false);
        			optRenovacao.Tipo_da_Oportunidade__c = RENOVACAO;
        			optRenovacao.RecordTypeId = [SELECT ID, SobjectType, DeveloperName FROM RecordType WHERE SobjectType = 'Opportunity' AND DeveloperName = 'Renovacao'].Id;
					optRenovacao.StageName = EM_RENOVACAO;
        			insert optRenovacao;

        Contract cf = TestUtils.criarContratoFilho(true, conta, cp, Test.getStandardPricebookId());
        		 cf.StartDate = Date.today().addDays(29).addYears(-1);
        		 cf.Status = ATIVO;
        		 cf.SBQQ__RenewalOpportunity__c = optRenovacao.Id;
        		 cf.SBQQ__Opportunity__c = optAdesao.Id;
        		 update cf;
        
        optRenovacao.SBQQ__RenewedContract__c = cf.Id;
        update optRenovacao;
    }
    
    @isTest
    static void cancelarContratoFilho_Test() {
        Contract contrato = [SELECT ID, Status FROM Contract LIMIT 1];
        Test.startTest();
        contrato.Status = CANCELADO;
        update contrato;
        Test.stopTest();
        
        List<Opportunity> optsRenovacao = [SELECT Id, StageName FROM Opportunity WHERE StageName =: FECHADOPERDIDO];
        System.assertEquals(1, optsRenovacao.size());
        
    }
    
    @isTest
    static void cancelarContratoFilhoSemPerderOppRenovacaoJaGanha() {
        Contract contrato = [SELECT ID, Status FROM Contract LIMIT 1];
        Opportunity opRenovacao = [SELECT ID, StageName FROM Opportunity WHERE Tipo_da_Oportunidade__c =: RENOVACAO];
        			opRenovacao.StageName = FECHADOGANHO;
        update opRenovacao;
        
        Test.startTest();
        contrato.Status = CANCELADO;
        update contrato;
        Test.stopTest();
        
        List<Opportunity> optsRenovacao = [SELECT Id, StageName FROM Opportunity WHERE StageName =: FECHADOPERDIDO];
        System.assertEquals(0, optsRenovacao.size());  
    }
}