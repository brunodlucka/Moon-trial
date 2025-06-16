@isTest
public class ExpirarDiariasVencidasSchedulerTest {

	@TestSetup
	static void makeData(){

		Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        Account conta = new Account();
        conta.Name = 'Teste';
        conta.Celular__c = '11987875454';
        insert conta;

        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.SBQQ__Account__c = conta.Id;
        insert quote;

        SBQQ__QuoteLine__c quoteline = new SBQQ__QuoteLine__c();
        quoteLine.SBQQ__Quote__c = quote.Id;
        quoteLine.SBQQ__Product__c = produto.Id;
        quoteLine.SBQQ__PricebookEntryId__c = Test.getStandardPricebookId();
        quoteLine.SBQQ__Quantity__c  = 7;
        quoteLine.SBQQ__ListPrice__c = 700;
        quoteLine.SBQQ__NetPrice__c = 700;
        insert quoteLine;

        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__OriginalQuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__QuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__Quantity__c = 7;
        assinatura.SBQQ__ListPrice__c = 700;
        assinatura.SBQQ__NetPrice__c = 700;
        insert assinatura;

        Asset ativo = TestUtils.criarAtivo(false, conta, produto, assinatura);
		ativo.Data_Validade_Fim__c = System.today().addDays(-2);
		ativo.Status = 'Disponível';
		insert ativo;
		
	}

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
        // System.assertEquals(3, diariasExpiradas.Size());
        // System.assertEquals('Expirado', diariasExpiradas[0].Status);
	}
}