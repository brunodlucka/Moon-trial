public class SurveyRepository extends AbstractRepository {

    public Survey__c obterPeloIdExterno(String idExterno){
        List<Survey__c> surveys = [SELECT Id,
                                   Completed_Surveys__c,
                                   IdExterno__c,
                                   Questions__c,
                                   Name
        FROM Survey__c
        WHERE IdExterno__c =: idExterno];

        if(surveys.size() > 0)
        return surveys[0];
        return null;
    }
}