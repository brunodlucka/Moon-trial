@isTest
public class AvaliacaoDeAtendimentoUseCaseTest {
    static final String PRIMEIRA_PERGUNTA = 'Em uma escala de 0 a 10 qual a nota que você daria para esse atendimento?';
    static final String SEGUNDA_PERGUNTA = 'Em uma escala de 0 a 10 o quanto você indicaria a Montreal para um amigo(a)?';
    static final String TERCEIRA_PERGUNTA = 'A sua solicitação foi atendida nesse contato?';
    static final Double ORDER_NUMBER_1 = 0;
    static final Double ORDER_NUMBER_2 = 1;
    static final Double ORDER_NUMBER_3 = 2;

    @TestSetup
    static void criarDados(){

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Survey__c survey = TestUtils.criarSurveyTelefoniaEChat(true);
        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        List<Survey_Question__c> questions = new List<Survey_Question__c>();
        Survey_Question__c question;
        question = TestUtils.criarSurveyQuestion(false, survey.Id, PRIMEIRA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_NOTA_ATENDIMENTO, ORDER_NUMBER_1);
        questions.add(question);
        question = TestUtils.criarSurveyQuestion(false, survey.Id, SEGUNDA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_PROBABILIDADE_INDICACAO, ORDER_NUMBER_2);
        questions.add(question);
        question = TestUtils.criarSurveyQuestion(false, survey.Id, TERCEIRA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_SOLICITACAO_ATENDIDA, ORDER_NUMBER_3);
        questions.add(question);
        insert questions;

    }

    @isTest
    public static void deveCriarSurveyTakerESurveyQuestionResponseComSucesso(){

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Protocolo__c protocolo = TestUtils.obterPrimeiroProtocoloEncontrado();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Survey__c survey = TestUtils.obterPrimeiraSurveyTelefoniaEChatEncontrada();
        Integer notaDoAtendimento = 10;
        Integer probabilidadeDeIndicacao = 9;
        
        Test.startTest();
        new AvaliacaoDeAtendimentoUseCase(conta.Id, protocolo.Id, notaDoAtendimento, probabilidadeDeIndicacao).executar();
        Test.stopTest();

        SurveyTaker__c surveyTaker = obterSurveyTaker();

        System.assertEquals(survey.Id, surveyTaker.Survey__c,  'Deveria ter preenchido o campo de referência Survey__c');
        System.assertEquals(protocolo.id, surveyTaker.Protocolo__c, 'Deveria ter preenchido o campo de referência Protocolo__c');
        System.assertEquals(contato.Id, surveyTaker.Contact__c,  'Deveria ter preenchido o campo de referência Contact__c');
        System.assertEquals(UserInfo.getUserId(), surveyTaker.User__c,  'Deveria ter preenchido o campo de referência User__c');
        System.assertEquals(true, surveyTaker.Completed__c,  'Deveria ter preenchido o campo booleano Completed__c');

        List<Survey_Question__c> questions = obterSurveyQuestion();

        List<SurveyQuestionResponse__c> responses = obterSurveyQuestionResponse();
        System.assertEquals(3, responses.size(), 'Deveria ter criado 3 respostas.');

        for(SurveyQuestionResponse__c response : responses){

            System.assertEquals(surveyTaker.id, response.SurveyTaker__c, 'Deveria ter vinculado a SurveyTaker às 3 respostas.');

            if(response.Survey_Question__r.IdExterno__c == IdExternoQuestion.ID_EXTERNO_QUESTAO_NOTA_ATENDIMENTO){
                System.assertEquals('10', response.Response__c, 'Deveria ter preenchido o campo Response__c');
            }
            if(response.Survey_Question__r.IdExterno__c == IdExternoQuestion.ID_EXTERNO_QUESTAO_PROBABILIDADE_INDICACAO){
                System.assertEquals('9', response.Response__c, 'Deveria ter preenchido o campo Response__c');
            }
        }

    }

    @isTest
    public static void deveCriarSurveyTakerESurveyQuestionResponseComSucessoPeloConstrutorSecundarioTest(){
        MessagingSession sessaoMsg = MessagingSessionTestFactory.criarRegistroDeMessagingSession();

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Protocolo__c protocolo = TestUtils.obterPrimeiroProtocoloEncontrado();
        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        Survey__c survey = TestUtils.obterPrimeiraSurveyTelefoniaEChatEncontrada();
        Integer notaDoAtendimento = 10;
        Integer probabilidadeDeIndicacao = 9;
<<<<<<< HEAD
        String solicitacaoAtendida = 'Sim';
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

        sessaoMsg.Conta__c = conta.Id;
        sessaoMsg.Protocolo__c = protocolo.Id;
        update sessaoMsg;

        Test.startTest();
<<<<<<< HEAD
        new AvaliacaoDeAtendimentoUseCase(sessaoMsg.Id, notaDoAtendimento, probabilidadeDeIndicacao, solicitacaoAtendida).executar();
=======
        new AvaliacaoDeAtendimentoUseCase(sessaoMsg.Id, notaDoAtendimento, probabilidadeDeIndicacao).executar();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        Test.stopTest();

        SurveyTaker__c surveyTaker = obterSurveyTaker();

        System.assertEquals(survey.Id, surveyTaker.Survey__c,  'Deveria ter preenchido o campo de referência Survey__c');
        System.assertEquals(protocolo.id, surveyTaker.Protocolo__c, 'Deveria ter preenchido o campo de referência Protocolo__c');
        System.assertEquals(contato.Id, surveyTaker.Contact__c,  'Deveria ter preenchido o campo de referência Contact__c');
        System.assertEquals(UserInfo.getUserId(), surveyTaker.User__c,  'Deveria ter preenchido o campo de referência User__c');
        System.assertEquals(true, surveyTaker.Completed__c,  'Deveria ter preenchido o campo booleano Completed__c');

        List<Survey_Question__c> questions = obterSurveyQuestion();

        List<SurveyQuestionResponse__c> responses = obterSurveyQuestionResponse();
<<<<<<< HEAD
        System.assertEquals(3, responses.size(), 'Deveria ter criado 3 respostas.');
=======
        System.assertEquals(2, responses.size(), 'Deveria ter criado 2 respostas.');
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }    

    @isTest
    public static void deveLancarExcecaoQuandoNaoEncontrarAConta(){
        String idDeContaFalso = '012WW97ACCOUNTFAKE';
        Protocolo__c protocolo = TestUtils.obterPrimeiroProtocoloEncontrado();
        Integer notaDoAtendimento = 10;
        Integer probabilidadeDeIndicacao = 10;
          
        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;

        Test.startTest();
        try {
            new AvaliacaoDeAtendimentoUseCase(idDeContaFalso, protocolo.Id, notaDoAtendimento, probabilidadeDeIndicacao).executar();
        }
        catch (AvaliacaoDeAtendimentoUseCase.ContaNaoEncontradaException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'A conta `' + idDeContaFalso + '` não foi encontrada.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveLancarExcecaoQuandoNaoEncontrarOProtocolo(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        String idDeProtocoloFalso = '1a0400FAKEPROTOCOL';
        Integer notaDoAtendimento = 10;
        Integer probabilidadeDeIndicacao = 10;

        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;

        Test.startTest();
        try {
            new AvaliacaoDeAtendimentoUseCase(conta.Id, idDeProtocoloFalso, notaDoAtendimento, probabilidadeDeIndicacao).executar();
        }
        catch (AvaliacaoDeAtendimentoUseCase.ProtocoloNaoEncontradoException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'O protocolo `' + idDeProtocoloFalso + '` não foi encontrado.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveLancarExcecaoQuandoNaoEncontrarASurvey(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Protocolo__c protocolo = TestUtils.obterPrimeiroProtocoloEncontrado();
        Survey__c survey = TestUtils.obterPrimeiraSurveyTelefoniaEChatEncontrada();
        delete survey;
        Integer notaDoAtendimento = 10;
        Integer probabilidadeDeIndicacao = 10;
        
        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;
        
        Test.startTest();
        try {
            new AvaliacaoDeAtendimentoUseCase(conta.Id, protocolo.Id, notaDoAtendimento, probabilidadeDeIndicacao).executar();
        }
        catch (AvaliacaoDeAtendimentoUseCase.PesquisaNaoEncontradaException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'A pesquisa de avaliação não foi encontrada.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    @isTest
    public static void deveLancarExcecaoQuandoNaoEncontrarAsPerguntasDaPesquisa(){
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Protocolo__c protocolo = TestUtils.obterPrimeiroProtocoloEncontrado();
        Integer notaDoAtendimento = 10;
        Integer probabilidadeDeIndicacao = 10;
  
        List<Survey_Question__c> questions = obterSurveyQuestion();
        delete questions;
        
        Boolean excecaoFoiLancada = false;
        String mensagemDeExcecao;
        
        Test.startTest();
        try {
            new AvaliacaoDeAtendimentoUseCase(conta.Id, protocolo.Id, notaDoAtendimento, probabilidadeDeIndicacao).executar();
        }
        catch (AvaliacaoDeAtendimentoUseCase.PerguntasDaPesquisaNaoEncontradasException ex) {
            excecaoFoiLancada = true;
            mensagemDeExcecao = ex.getMessage();
        }
        Test.stopTest();

        String texto = 'As perguntas da pesquisa de avaliação não foram encontradas.';

        System.assert(excecaoFoiLancada, 'Deveria ter lançado uma excecao');
        System.assert(mensagemDeExcecao.contains(texto), 'Deveria conter este texto');
    }

    //métodos auxiliares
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

    public static List<Survey_Question__c> obterSurveyQuestion(){
        return [SELECT Id, 
                    Question__c 
                FROM Survey_Question__c];
    }

}