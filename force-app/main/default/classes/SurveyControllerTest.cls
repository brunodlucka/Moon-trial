@isTest
public class SurveyControllerTest {
    
    @testSetup
    static void setup() {
        Survey__c survey = new Survey__c(
            Name = 'Avaliação de Facilidade Comunidade',
            IdExterno__c = 'SF-0002'
        );
        insert survey;

        Survey_Question__c question = new Survey_Question__c(
            Survey__c = survey.Id,
            Name = 'Qual foi o nível de facilidade para resolver sua solicitação? (sendo 0 muito d',
            Question__c = 'Qual foi o nível de facilidade para resolver sua solicitação? (sendo 0 muito difícil e 10 muito fácil)',
            IdExterno__c = 'SQAC-0005',
            Choices__c = '0\n1\n2\n3\n4\n5\n6\n7\n8\n9\n10',
            OrderNumber__c = 0
        );
        insert question;

        Account acc = TestUtils.criarConta(true);

        TestUtils.criarContato(acc,true);
    }

    @isTest
    static void testGetOptions() {
        Test.startTest();
        List<Survey_Question__c> questions = SurveyController.getOptions('SF-0002');
        Test.stopTest();

        System.assertEquals(1, questions.size(), 'Deveria ter retornado 1 pergunta');
        System.assertEquals('SQAC-0005', questions[0].IdExterno__c);
    }

    @isTest
    static void testGetOptionsNotFound() {
        try {
            SurveyController.getOptions('NON-EXISTENT');
            System.assert(false, 'Deveria ter lançado uma exceção');
        } catch (AuraHandledException e) {
            System.assertEquals('Script-thrown exception', e.getMessage(), 'Mensagem de erro incorreta');
        }
    }

    @isTest
    static void testSaveSurvey() {
        Survey__c survey = [SELECT Id FROM Survey__c WHERE IdExterno__c = 'SF-0002' LIMIT 1];
        Survey_Question__c question = [SELECT Id, IdExterno__c FROM Survey_Question__c LIMIT 1];
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact LIMIT 1];
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssuntoAdicaoDeDiarias(true);
        Case c = TestUtils.criarCaso(true, acc, ctt, assunto);
        
        Map<String, String> responsesMap = new Map<String, String>{
            question.IdExterno__c => '10'
        };

        Test.startTest();
        SurveyController.saveSurvey(c.Id, c.Protocolo__c, null, 'SF-0002', responsesMap);
        Test.stopTest();

        List<SurveyTaker__c> takers = [SELECT Id, Case__c, Protocolo__c FROM SurveyTaker__c WHERE Survey__c = :survey.Id];
        System.assertEquals(1, takers.size(), 'Deveria ter criado 1 SurveyTaker');
        System.assertEquals(c.Id, takers[0].Case__c);

        List<SurveyQuestionResponse__c> responses = [SELECT Id, Response__c FROM SurveyQuestionResponse__c WHERE SurveyTaker__c = :takers[0].Id];
        System.assertEquals(1, responses.size(), 'Deveria ter criado 1 SurveyQuestionResponse');
        System.assertEquals('10', responses[0].Response__c, 'A resposta deveria ser "10"');
    }

    @isTest
    static void testSaveSurveyNotFound() {
        try {
            SurveyController.saveSurvey(null, null, null, 'NON-EXISTENT', new Map<String, String>());
            System.assert(false, 'Deveria ter lançado uma exceção');
        } catch (Exception e) {
            System.assert(e instanceof AuraHandledException);
        }
    }

    @isTest
    static void testObterCasoDaConta() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact LIMIT 1];
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssuntoAdicaoDeDiarias(true);
        Case c = TestUtils.criarCaso(true, acc, ctt, assunto);

        Test.startTest();
        Map<String, String> result = SurveyController.obterCasoDaConta(acc.Id, 'AS-0002');
        Test.stopTest();

        System.assertEquals(c.Id, result.get('caseId'));
        System.assertEquals(c.Protocolo__c, result.get('protocolId'));
    }

    @isTest
    static void testObterCasoDaContaSemIdConta() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact LIMIT 1];
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssuntoAdicaoDeDiarias(true);
        Case c = TestUtils.criarCaso(true, acc, ctt, assunto);

        User u = TestUtils.criarUsuarioPortal(acc, ctt, true);

        System.runAs(u) {
            Test.startTest();
            Map<String, String> result = SurveyController.obterCasoDaConta(null, 'AS-0002');
            Test.stopTest();

            System.assertEquals(c.Id, result.get('caseId'));
        }
    }

    @isTest
    static void testObterDadosDoCaso() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact LIMIT 1];

        Administracao_de_Assuntos__c assunto = TestUtils.criarAssuntoAdicaoDeDiarias(true);
        
        Case c = TestUtils.criarCaso(true, acc, ctt, assunto);

        Test.startTest();
        Map<String, String> result = SurveyController.obterDadosDoCaso(null, 'AS-0002');
        Test.stopTest();
        
    }

    @isTest
    static void testOpcoesVazias() {
        Survey__c survey = new Survey__c(Name = 'Empty Survey', IdExterno__c = 'EMPTY');
        insert survey;

        try {
            SurveyController.getOptions('EMPTY');
            System.assert(false, 'Deveria ter lançado uma exceção');
        } catch (Exception e) {
            System.assert(e instanceof AuraHandledException);
        }
    }
}