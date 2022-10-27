@isTest
public class SurveyRepositoryTest {
    @TestSetup 
    static void criarDados() {
        Survey__c survey = TestUtils.criarSurveyTelefoniaEChat(true);
    }

    @isTest 
    static void obterPeloIdExterno() {
        Test.startTest();
        Survey__c survey = new SurveyRepository().obterPeloIdExterno('SF-0001');
        Test.stopTest();

        System.assert(survey !=null);
    }

    @isTest 
    static void obterPorId_Fail() {
        Test.startTest();
        Survey__c survey = new SurveyRepository().obterPeloIdExterno('NE-987654');
        Test.stopTest();

        System.assertEquals(null, survey);
    }
}