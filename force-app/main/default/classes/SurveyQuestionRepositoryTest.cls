@isTest
public with sharing class SurveyQuestionRepositoryTest {
    private static final String ID_INEXISTENTE = 'AAB98WF76JL54qUI96';
    private static final String PRIMEIRA_PERGUNTA = 'Em uma escala de 0 a 10 qual a nota que você daria para esse atendimento?';
    private static final String SEGUNDA_PERGUNTA = 'Em uma escala de 0 a 10 o quanto você indicaria a Montreal para um amigo(a)?';
    private static final Double ORDER_NUMBER_1 = 0;
    private static final Double ORDER_NUMBER_2 = 1;

    @TestSetup 
    static void criarDados() {
        Survey__c survey = TestUtils.criarSurveyTelefoniaEChat(true);

        List<Survey_Question__c> questions = new List<Survey_Question__c>();
        Survey_Question__c question;
        question = TestUtils.criarSurveyQuestion(false, survey.Id, PRIMEIRA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_NOTA_ATENDIMENTO, ORDER_NUMBER_1);
        questions.add(question);
        question = TestUtils.criarSurveyQuestion(false, survey.Id, SEGUNDA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_PROBABILIDADE_INDICACAO, ORDER_NUMBER_2);
        questions.add(question);
        insert questions;
    }

    @isTest 
    static void obterPeloIdDaSurvey() {
        Survey__c survey = [SELECT Id FROM Survey__c];     
        Test.startTest();
        List<Survey_Question__c> questions = new SurveyQuestionRepository().obterPeloIdDaSurvey(survey.Id);
        Test.stopTest();

        System.assert(!questions.isEmpty());
        System.assert(questions.size() == 2);
    }

    @isTest 
    static void obterPorId_Fail() {
        Test.startTest();
        List<Survey_Question__c> questions = new SurveyQuestionRepository().obterPeloIdDaSurvey(ID_INEXISTENTE);
        Test.stopTest();

        System.assert(questions.isEmpty());
    }
}
