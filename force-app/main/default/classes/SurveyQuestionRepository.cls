public class SurveyQuestionRepository extends AbstractRepository {

    public List<Survey_Question__c> obterPeloIdDaSurvey(String surveyId) {
        return [SELECT Id,
                Name,
                Type__c,
                Question__c,
                IdExterno__c,
                Survey__c,
                OrderNumber__c,
                Choices__c,
                Required__c
        FROM Survey_Question__c
        WHERE Survey__c =: surveyId];
    }

}