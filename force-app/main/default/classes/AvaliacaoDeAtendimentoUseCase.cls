public class AvaliacaoDeAtendimentoUseCase {
    String idDaConta;
    String idDoProtocolo;
    String idDoMessagingSession;
    Integer notaDoAtendimento;
    Integer probabilidadeDeIndicacao;
<<<<<<< HEAD
    String solicitacaoAtendida;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65

    MessagingSession msgSession;

    SurveyRepository surveyRepo;
    ContactRepository contactRepo;
    SurveyQuestionRepository surveyQuestionRepo;
    AccountRepository accountRepo;
    ProtocoloRepository protocolRepo;
    SurveyTakerRepository surveyTakerRepo;
    SurveyQuestionResponseRepository surveyQuestionResponseRepo;
    MessagingSessionRepository messagingSessionRepo;

    public AvaliacaoDeAtendimentoUseCase(
        String idDaConta,
        String idDoProtocolo,
        Integer notaDoAtendimento,
        Integer probabilidadeDeIndicacao
    ) {
        this.idDaConta = idDaConta;
        this.idDoProtocolo = idDoProtocolo;
        this.notaDoAtendimento = notaDoAtendimento;
        this.probabilidadeDeIndicacao = probabilidadeDeIndicacao;
        this.surveyRepo = new SurveyRepository();
        this.contactRepo = new ContactRepository();
        this.surveyQuestionRepo = new SurveyQuestionRepository();
        this.accountRepo = new AccountRepository();
        this.protocolRepo = new ProtocoloRepository();
        this.surveyTakerRepo = new SurveyTakerRepository();
        this.surveyQuestionResponseRepo = new SurveyQuestionResponseRepository();
    }

<<<<<<< HEAD
    public AvaliacaoDeAtendimentoUseCase(String messagingSessionId, Integer notaDoAtendimento, Integer probabilidadeDeIndicacao, String solicitacaoAtendida) {
=======
    public AvaliacaoDeAtendimentoUseCase(String messagingSessionId, Integer notaDoAtendimento, Integer probabilidadeDeIndicacao) {
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        this.idDoMessagingSession = messagingSessionId;
        this.messagingSessionRepo = new MessagingSessionRepository();

        this.msgSession = this.messagingSessionRepo.obterSessaoDoMessagingPorId(this.idDoMessagingSession);
        
        this.idDaConta = this.msgSession.Conta__c;
        this.idDoProtocolo = this.msgSession.Protocolo__c;
        this.notaDoAtendimento = notaDoAtendimento;
        this.probabilidadeDeIndicacao = probabilidadeDeIndicacao;
<<<<<<< HEAD
        this.solicitacaoAtendida = solicitacaoAtendida;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        this.surveyRepo = new SurveyRepository();
        this.contactRepo = new ContactRepository();
        this.surveyQuestionRepo = new SurveyQuestionRepository();
        this.accountRepo = new AccountRepository();
        this.protocolRepo = new ProtocoloRepository();
        this.surveyTakerRepo = new SurveyTakerRepository();
        this.surveyQuestionResponseRepo = new SurveyQuestionResponseRepository();
    }

    public void executar() {

        if (String.isEmpty(this.idDoMessagingSession)) {
            Account conta = this.accountRepo.obterPorId(this.idDaConta);
            if (conta == null) {
                throw new ContaNaoEncontradaException('A conta `' + this.idDaConta + '` não foi encontrada.');
            }
    
            Protocolo__c protocolo = this.protocolRepo.obterPorId(this.idDoProtocolo);
            if (protocolo == null) {
                throw new ProtocoloNaoEncontradoException('O protocolo `' + this.idDoProtocolo + '` não foi encontrado.'); 
            }
        }

        executarProcessosSalesforce();
    }

    private void executarProcessosSalesforce() {
        Savepoint sp = Database.setSavepoint();
        try {
            criarRegistros();
        } catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    private void criarRegistros() {
        Survey__c survey = this.surveyRepo.obterPeloIdExterno(IdExternoSurvey.TELEFONIA_CHAT);
        if (survey == null) {
            throw new PesquisaNaoEncontradaException('A pesquisa de avaliação não foi encontrada.');
        }

        List<Survey_Question__c> questions = this.surveyQuestionRepo.obterPeloIdDaSurvey(survey.Id);
        if (questions == null || questions.isEmpty()) {
            throw new PerguntasDaPesquisaNaoEncontradasException('As perguntas da pesquisa de avaliação não foram encontradas.');
        }

        SurveyTaker__c surveyTaker = criarSurveyTaker(survey.Id);
        criarSurveyQuestionsResponses(questions, surveyTaker);
    }

    private SurveyTaker__c criarSurveyTaker(String surveyId) {
        SurveyTaker__c surveyTaker = new SurveyTaker__c(
            Survey__c = surveyId,
            Protocolo__c = this.idDoProtocolo,
            Contact__c = this.idDaConta != null ? this.contactRepo.obterContatoPrincipalDa(this.idDaConta).Id : null,
            User__c = UserInfo.getUserId(),
            SessaoDoMessaging__c = this.idDoMessagingSession,
            Completed__c = true
        );

        this.surveyTakerRepo.cadastrar(surveyTaker);

        return surveyTaker;
    }

    private void criarSurveyQuestionsResponses(List<Survey_Question__c> surveyQuestions, SurveyTaker__c surveyTaker) {
        List<SurveyQuestionResponse__c> responses = new List<SurveyQuestionResponse__c>();

        for(Survey_Question__c question : surveyQuestions) {
            if (question.IdExterno__c == IdExternoQuestion.ID_EXTERNO_QUESTAO_NOTA_ATENDIMENTO) {
<<<<<<< HEAD
                responses.add(montarResponse(question, this.notaDoAtendimento, surveyTaker, null));
            }
            else if (question.IdExterno__c == IdExternoQuestion.ID_EXTERNO_QUESTAO_PROBABILIDADE_INDICACAO) {
                responses.add(montarResponse(question, this.probabilidadeDeIndicacao, surveyTaker, null));
            }
            else if (question.IdExterno__c == IdExternoQuestion.ID_EXTERNO_QUESTAO_SOLICITACAO_ATENDIDA) {
                responses.add(montarResponse(question, null, surveyTaker, this.solicitacaoAtendida));
=======
                responses.add(montarResponse(question, this.notaDoAtendimento, surveyTaker));
            }
            else if (question.IdExterno__c == IdExternoQuestion.ID_EXTERNO_QUESTAO_PROBABILIDADE_INDICACAO) {
                responses.add(montarResponse(question, this.probabilidadeDeIndicacao, surveyTaker));
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            }
        }

        this.surveyQuestionResponseRepo.cadastrar(responses);
    }

<<<<<<< HEAD
    private SurveyQuestionResponse__c montarResponse(Survey_Question__c question, Integer nota, SurveyTaker__c surveyTaker, String solicitacaoAtendida) {
        SurveyQuestionResponse__c response = new SurveyQuestionResponse__c();

        response.Survey_Question__c = question.Id;
        response.Response__c = nota != null ? String.valueOf(nota) : solicitacaoAtendida;
=======
    private SurveyQuestionResponse__c montarResponse(Survey_Question__c question, Integer nota, SurveyTaker__c surveyTaker) {
        SurveyQuestionResponse__c response = new SurveyQuestionResponse__c();

        response.Survey_Question__c = question.Id;
        response.Response__c = String.valueOf(nota);
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        response.SurveyTaker__c = surveyTaker.Id;

        return response;
    }

    public class ContaNaoEncontradaException extends Exception {}
    public class ProtocoloNaoEncontradoException extends Exception {}
    public class PesquisaNaoEncontradaException extends Exception {}
    public class PerguntasDaPesquisaNaoEncontradasException extends Exception {}
}