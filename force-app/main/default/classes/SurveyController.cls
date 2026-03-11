public without sharing class SurveyController {
    public static SurveyRepository surveyRepo = new SurveyRepository();
    public static SurveyQuestionRepository surveyQuestionRepo = new SurveyQuestionRepository();
    public static SurveyTakerRepository surveyTakerRepo = new SurveyTakerRepository();
    public static SurveyQuestionResponseRepository surveyQuestionResponseRepo = new SurveyQuestionResponseRepository();
    public static Log log = new Log();

    @AuraEnabled
    public static string obterIdExternoSurvey(){
        return IdExternoSurvey.AVALIACAO_DE_FACILIDADE_COMUNIDADE;
    }
    
    @AuraEnabled
    public static void saveSurvey(String caseId, String protocolId, String resgateId, String surveyExternalId, Map<String, String> responsesMap) {
        try {
            Survey__c survey = surveyRepo.obterPeloIdExterno(surveyExternalId);
            if (survey == null) {
                throw new AuraHandledException('A pesquisa não foi encontrada.');
            }
            
            Id userId = UserInfo.getUserId();
            List<User> userList = [SELECT ContactId FROM User WHERE Id = :userId LIMIT 1];
            Id contactId = !userList.isEmpty() ? userList[0].ContactId : null;

            SurveyTaker__c taker = (SurveyTaker__c) surveyTakerRepo.cadastrar(new SurveyTaker__c(
                Survey__c = survey.Id,
                Case__c = caseId,
                Protocolo__c = protocolId,
                Resgate__c = resgateId,
                User__c = userId,
                Contact__c = contactId,
                Completed__c = true
            ));

            List<Survey_Question__c> questions = surveyQuestionRepo.obterPeloIdDaSurvey(survey.Id);
            List<SurveyQuestionResponse__c> responsesToBeCreated = new List<SurveyQuestionResponse__c>();

            for (Survey_Question__c q : questions) {
                if (responsesMap.containsKey(q.IdExterno__c)) {
                    responsesToBeCreated.add(new SurveyQuestionResponse__c(
                        SurveyTaker__c = taker.Id,
                        Survey_Question__c = q.Id,
                        Response__c = responsesMap.get(q.IdExterno__c)
                    ));
                }
            }

            if (!responsesToBeCreated.isEmpty()) {
                surveyQuestionResponseRepo.cadastrar(responsesToBeCreated);
            }
        } catch (Exception e) {
            Id userId = UserInfo.getUserId();
            User currentUser = [SELECT Contact.AccountId FROM User WHERE Id = :userId LIMIT 1];
            Id accountId = currentUser?.Contact?.AccountId ?? null;
            if(accountId != null){
                log.setContaId(accountId);
            }
            log.excecao(e);
            
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, String> obterCasoDaConta(String accountId, String assuntoIdExterno) {
        try {
            Map<String, String> results = new Map<String, String>();
            if(accountId==null){
                accountId = [SELECT Contact.AccountId FROM User WHERE Id =: System.UserInfo.getUserId()][0].Contact?.AccountId;
            }
            List<Case> cases = [SELECT Id, Protocolo__c 
                                FROM Case 
                                WHERE AccountId =:accountId
                                AND Assunto__r.Id_externo__c = :assuntoIdExterno 
                                ORDER BY CreatedDate DESC 
                                LIMIT 1];
            if (!cases.isEmpty()) {
                results.put('caseId', cases[0].Id);
                results.put('protocolId', cases[0].Protocolo__c);
            }
            return results;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Survey_Question__c> getOptions(String surveyExternalId){
        try {
            Survey__c survey = surveyRepo.obterPeloIdExterno(surveyExternalId);
            if (survey == null) {
                throw new AuraHandledException('A pesquisa de avaliação não foi encontrada.');
            }


            List<Survey_Question__c> questions = surveyQuestionRepo.obterPeloIdDaSurvey(survey.Id);
            if (questions == null || questions.isEmpty()) {
                throw new AuraHandledException('As perguntas da pesquisa de avaliação não foram encontradas.');
            }

            return questions;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, String> obterDadosDoCaso(String resgateId, String assuntoIdExterno) {
        try {
            Map<String, String> results = new Map<String, String>();
            List<Case> cases = [SELECT Id, Protocolo__c 
                                FROM Case 
                                WHERE Resgate__c = :resgateId 
                                AND Assunto__r.Id_externo__c = :assuntoIdExterno 
                                ORDER BY CreatedDate DESC 
                                LIMIT 1];
            if (!cases.isEmpty()) {
                results.put('caseId', cases[0].Id);
                results.put('protocolId', cases[0].Protocolo__c);
            }
            return results;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}