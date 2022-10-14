@isTest
public class AvaliacaoDeAtendimentoBotControllerTest {

    static final String PRIMEIRA_PERGUNTA = 'Em uma escala de 1 a 10 qual a nota que você daria para esse atendimento?';
    static final String SEGUNDA_PERGUNTA = 'Em uma escala de 1 a 10 o quanto você indicaria a Montreal para um amigo(a)?';
    static final Double ORDER_NUMBER_1 = 0;
    static final Double ORDER_NUMBER_2 = 1;
   
    @TestSetup
    public static void criarDadosTest(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);
        Survey__c survey = TestUtils.criarSurveyTelefoniaEChat(true);

        System.debug('conta criada -> '+conta);
        System.debug('protocolo criado -> '+protocolo);
        System.debug('survey criada -> '+survey);

        List<Survey_Question__c> questions = new List<Survey_Question__c>();
        Survey_Question__c question;
        question = TestUtils.criarSurveyQuestion(false, survey.Id, PRIMEIRA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_NOTA_ATENDIMENTO, ORDER_NUMBER_1);
        questions.add(question);
        question = TestUtils.criarSurveyQuestion(false, survey.Id, SEGUNDA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_PROBABILIDADE_INDICACAO, ORDER_NUMBER_2);
        questions.add(question);
        insert questions; 

        System.debug('questions inseridas -> ' +questions);

    }

    @isTest
    public static void enviarPesquisaDeSatisfacaoPeloChatBot(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Protocolo__c protocolo = obterProtocolo();
        Integer notaDoAtendimento = 8;
        Integer probabilidadeDeIndicacao = 9;
        Survey__c survey = TestUtils.obterPrimeiraSurveyTelefoniaEChatEncontrada();

        AvaliacaoDeAtendimentoBotController.BotInputs input = new AvaliacaoDeAtendimentoBotController.BotInputs();
        input.conta = conta;
        input.protocolo = protocolo;
        input.notaDoAtendimento = notaDoAtendimento;
        input.probabilidadeDeIndicacao = probabilidadeDeIndicacao;

        Test.startTest();
        List<AvaliacaoDeAtendimentoBotController.BotOutputs> outputs = AvaliacaoDeAtendimentoBotController.iniciar(new List<AvaliacaoDeAtendimentoBotController.BotInputs>{input});
        Test.stopTest();

        SurveyTaker__c surveyTaker = obterSurveyTaker();
        List<SurveyQuestionResponse__c> responses = obterSurveyQuestionResponse();

        System.assertEquals(true, outputs[0].sucesso, 'Deveria ter enviado a pesquisa de satisfação.');
        System.assert(surveyTaker != null, 'Deveria ter criado a survey taker.');
        System.assert(!responses.isEmpty(), 'Deveria ter criado uma lista de respostas.');
        System.assert(responses.size() == 2, 'Deveria ter criado duas respostas.');

    }

    @isTest
    public static void cenarioExcecaoTest() {
        List<AvaliacaoDeAtendimentoBotController.BotOutputs> outputs = AvaliacaoDeAtendimentoBotController.iniciar(new List<AvaliacaoDeAtendimentoBotController.BotInputs>());

        Log__c log = obterLog();

        System.assert(outputs[0].sucesso == false, 'A variável sucesso deveria ser falso');
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    //métodos auxiliares
    public static Protocolo__c obterProtocolo(){
        return [SELECT Id,
                       Conta__c,
                       Name
                FROM Protocolo__c ];
    } 

    public static Log__c obterLog(){
        return [SELECT Id 
                FROM Log__c 
                WHERE Tipo__c =: LogTipo.EXCECAO];
    }

    public static SurveyTaker__c obterSurveyTaker(){
        return [SELECT Id, 
                    Survey__c, 
                    Protocolo__c, 
                    Contact__c, 
                    User__c, 
                    Completed__c 
                FROM SurveyTaker__c LIMIT 1];
    }  
    
    public static List<SurveyQuestionResponse__c> obterSurveyQuestionResponse(){
        return [SELECT Id, 
                    Name, 
                    Survey_Question__c, 
                    Survey__c, 
                    SurveyTaker__c, 
                    Response__c,
                    Survey_Question__r.IdExterno__c
                FROM SurveyQuestionResponse__c];
    }
}
