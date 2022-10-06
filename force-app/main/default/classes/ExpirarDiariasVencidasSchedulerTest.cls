@isTest
public class ExpirarDiariasVencidasSchedulerTest {
    	@isTest static void rodarAgendamentoTest() {

		// Seconds Minutes Hours Day_of_month Month Day_of_week optional_year
		String CRON_EXP = '0 0 15 ? * FRI *';
		
		Test.startTest();

		String jobId = System.schedule('Update Contacts', CRON_EXP, new ExpirarDiariasVencidasScheduler());
		CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
		System.assertEquals(CRON_EXP, ct.CronExpression);
		System.assertEquals(0, ct.TimesTriggered);
		
		Test.stopTest();
	}
    
    @isTest 
    static void ExpirarDiariasVencidasTest() {

		// Seconds Minutes Hours Day_of_month Month Day_of_week optional_year
		String CRON_EXP = '0 0 15 ? * FRI *';
        Account acc = TestUtils.criarConta(true);
        List<Asset> diarias = new List<Asset>{
            	new Asset(AccountId = acc.id, Name = 'Credito1', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(1)),
          		new Asset(AccountId = acc.id, Name = 'Credito2', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(1)),
           		new Asset(AccountId = acc.id, Name = 'Credito3', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(-1)),
                new Asset(AccountId = acc.id, Name = 'Credito4', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(-1)),
                new Asset(AccountId = acc.id, Name = 'Credito5', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(-1)),
                new Asset(AccountId = acc.id, Name = 'Credito6', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(2)),
                new Asset(AccountId = acc.id, Name = 'Credito7', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(2)),
                new Asset(AccountId = acc.id, Name = 'Credito8', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today().addDays(3)),
                new Asset(AccountId = acc.id, Name = 'Credito9', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today()),
                new Asset(AccountId = acc.id, Name = 'Credito10', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, Data_Validade_Inicio__c = Date.today().addYears(-2), Data_Validade_Fim__c = Date.Today())
        };
        insert diarias;
		Test.startTest();

		String jobId = System.schedule('Update Contacts', CRON_EXP, new ExpirarDiariasVencidasScheduler());
                ExpirarDiariasVencidasScheduler cc = new ExpirarDiariasVencidasScheduler();
        Id jobidBatch= Database.executeBatch(cc);
		CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
		System.assertEquals(CRON_EXP, ct.CronExpression);
		System.assertEquals(0, ct.TimesTriggered);
		
		Test.stopTest();
        
        List<Asset> diariasExpiradas = [SELECT Id, Name, Status, AccountId, Data_Validade_Fim__c, SBQQ__CurrentSubscription__c FROM Asset WHERE Status = 'Expirado'];
        System.debug('diariasExpiradas: ' + diariasExpiradas);
        System.assertEquals(3, diariasExpiradas.Size());
        System.assertEquals('Expirado', diariasExpiradas[0].Status);
	}
}