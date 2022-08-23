@isTest
public class ExcluirLogsSchedulerTest {
	@isTest static void deleteLogScheduleTest() {

		// Seconds Minutes Hours Day_of_month Month Day_of_week optional_year
		String CRON_EXP = '0 0 15 ? * FRI *';
		
		Test.startTest();

		String jobId = System.schedule('Update Contacts', CRON_EXP, new ExcluirLogsScheduler());
		CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
		System.assertEquals(CRON_EXP, ct.CronExpression);
		System.assertEquals(0, ct.TimesTriggered);
		
		Test.stopTest();

	}
}