/**
 * @Author: Bruno Pereira
 * @Descrição: Repositorio do objeto Contract
 * @Data: 13/09/2021
 */
@isTest
public class ContractRepositoryTest {
	@testSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(true);
        Id catalogoId = Test.getStandardPricebookId();
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoId);
    }
    
    @isTest
    static void obterPorIdTest_Sucess_Test() {
        Contract contrato = [SELECT ID FROM Contract LIMIT 1];
        
        Test.startTest();
        Contract contratoResultado = new ContractRepository().obterPor(contrato.Id);
        List<Contract> contratosResultado = new ContractRepository().obterPor(new List<String>{contrato.Id});
        Test.StopTest();
        
        System.assert(contratoResultado != null);
        System.assert(contratosResultado.size() == 1);
    }
    
    @isTest
    static void obterPorIdTest_Fail_Test() {
     
        Test.startTest();
        Contract contratoResultado = new ContractRepository().obterPor('2');
        Test.StopTest();
        
        System.assert(contratoResultado == null);
    }
    
    @isTest
    static void cocontratosA29DiasDoVencimento_Test() {
        Contract contrato = [SELECT ID,StartDate, SBQQ__RenewalForecast__c FROM Contract LIMIT 1];
				 contrato.StartDate = Date.Today().addDays(30).addYears(-1);
        		 contrato.SBQQ__RenewalForecast__c = false;
        update contrato;
		
        Test.startTest();
        List<Contract> contratosResultado = new ContractRepository().contratosA29DiasDoVencimento();
        Test.stopTest();
        
        System.assertEquals(1, contratosResultado.size());
    }

    @isTest
    public static void obterContratosAtivosDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Test.startTest();
        List<Contract> contratos = new ContractRepository().obterContratosAtivosDa(conta);
        Test.stopTest();

        System.assertEquals(1, contratos.size());
    }
    
    @isTest
    public static void obterPorSetTest() {
       Contract contrato = [SELECT Id FROM Contract];
       Set<Id> setIdTest = new Set<Id>{contrato.id};
            
       Test.startTest();
       List<Contract> contratos = new ContractRepository().obterPor(setIdTest);
       Test.stopTest();

       System.assert(contratos.size() != 0);
    }

    @isTest
    public static void obterCasosParaCongelamentoPorIdDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Contract contrato = [SELECT ID, Data_inicio_congelamento__c FROM Contract];
        contrato.Data_inicio_congelamento__c = null;

        update contrato;

        Test.startTest();
        List<Contract> contratosResultado = new ContractRepository().obterCasosParaCongelamentoPor(conta.Id);
        Test.stopTest();

        System.assertEquals(1, contratosResultado.size());
    }

    @isTest
    public static void obterContratosAtivosSemIdAssinaturaSapTest() {
        Contract contrato = [SELECT Id, SBQQ__Quote__c, Id_Assinatura_SAP__c FROM Contract LIMIT 1];
        contrato.Id_Assinatura_SAP__c = null;
        update contrato;

        Test.startTest();
        List<Contract> contratos = new ContractRepository().obterContratosAtivosSemIdAssinaturaSap();
        Test.stopTest();

        System.assertEquals(1, contratos.size());
    }

    @isTest
    public static void obterContratosEncerrandoHojeTest() {
        Contract contrato = [SELECT Id, StartDate, EndDate, SBQQ__RenewalForecast__c, SBQQ__RenewalQuoted__c FROM Contract LIMIT 1];
        contrato.StartDate = Date.Today().addYears(-1).addDays(1);
        contrato.SBQQ__RenewalForecast__c = true;
        contrato.SBQQ__RenewalQuoted__c = false;
        update contrato;

        Test.startTest();
        List<Contract> contratos = new ContractRepository().contratosEncerrandoHoje();
        Test.stopTest();

        System.assertEquals(1, contratos.size());
    }
}