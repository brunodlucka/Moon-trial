@isTest
public class AvaliacaoDeAtendimentoURAControllerTest {
    private static final String PRIMEIRA_PERGUNTA = 'Em uma escala de 0 a 10 qual a nota que você daria para esse atendimento?';
    private static final String SEGUNDA_PERGUNTA = 'Em uma escala de 0 a 10 o quanto você indicaria a Montreal para um amigo(a)?';
    private static final Double ORDER_NUMBER_1 = 0;
    private static final Double ORDER_NUMBER_2 = 1;

    @isTest
    public static void deveRetornarFalhaEStatusCode400SeOParamentroIdDaContaNaoForEnviado(){
        configurarCenarioDeIntegracao();
        String idDoProtocolo = 'AAFF1254FEWVEE';
        Integer notaDoAtendimento = 10;
        Integer probabilidadeDeIndicacao = 10;
        String mensagem = 'O parâmetro `idDaConta` está nulo ou vazio.';

        Test.startTest();
        AvaliacaoDeAtendimentoURAController.Resposta resposta = AvaliacaoDeAtendimentoURAController.executar(null, idDoProtocolo, notaDoAtendimento, probabilidadeDeIndicacao);
        Test.stopTest();

        System.assert(resposta instanceOf AvaliacaoDeAtendimentoURAController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado status 400.');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        
    } 

    @isTest
    public static void deveRetornarFalhaEStatusCode400SeOParamentroIdDoProtocoloNaoForEnviado(){
        Account conta = TestUtils.criarConta(true);
        configurarCenarioDeIntegracao();
        Integer notaDoAtendimento = 10;
        Integer probabilidadeDeIndicacao = 10;
        String mensagem = 'O parâmetro `idDoProtocolo` está nulo ou vazio.';

        Test.startTest();
        AvaliacaoDeAtendimentoURAController.Resposta resposta = AvaliacaoDeAtendimentoURAController.executar(conta.Id, null, notaDoAtendimento, probabilidadeDeIndicacao);
        Test.stopTest();

        System.assert(resposta instanceOf AvaliacaoDeAtendimentoURAController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual());
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');

    }

    @isTest
    public static void deveRetornarFalhaEStatusCode400SeOParamentroNotaDoAtendimentoNaoForEnviado(){
        Account conta = TestUtils.criarConta(true);
        configurarCenarioDeIntegracao();
        String idDoProtocolo = 'AAFF1254FEWVEE';
        Integer probabilidadeDeIndicacao = 10;
        String mensagem = 'O parâmetro `notaDoAtendimento` está nulo ou vazio.'; 

        Test.startTest();
        AvaliacaoDeAtendimentoURAController.Resposta resposta = AvaliacaoDeAtendimentoURAController.executar(conta.Id, idDoProtocolo, null, probabilidadeDeIndicacao);
        Test.stopTest();

        System.assert(resposta instanceOf AvaliacaoDeAtendimentoURAController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual());
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
    }

    @isTest
    public static void deveRetornarFalhaEStatusCode400SeOParamentroProbabilidadeDeIndicacaoNaoForEnviado(){
        Account conta = TestUtils.criarConta(true);
        configurarCenarioDeIntegracao();
        String idDoProtocolo = 'AAFF1254FEWVEE';
        Integer notaDoAtendimento = 10;
        String mensagem = 'O parâmetro `probabilidadeDeIndicacao` está nulo ou vazio.';

        Test.startTest();
        AvaliacaoDeAtendimentoURAController.Resposta resposta = AvaliacaoDeAtendimentoURAController.executar(conta.Id, idDoProtocolo, notaDoAtendimento, null);
        Test.stopTest();

        System.assert(resposta instanceOf AvaliacaoDeAtendimentoURAController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(400, obterCodigoDeStatusDaRespostaAtual());
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso.');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem.');
    }

    @isTest
    public static void deveRetornarSucessoEStatusCode200SeTodosOsParametrosForemPassadosCorretamente(){
        criarRegistros();
        configurarCenarioDeIntegracao();
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);
        Integer notaDoAtendimento = 9;
        Integer probabilidadeDeIndicacao = 10;

        Test.startTest();
        AvaliacaoDeAtendimentoURAController.Resposta resposta = AvaliacaoDeAtendimentoURAController.executar(conta.Id, protocolo.Id, notaDoAtendimento, probabilidadeDeIndicacao);
        Test.stopTest();

        String mensagem = 'As informações foram inseridas com sucesso!';

        System.assert(resposta instanceOf AvaliacaoDeAtendimentoURAController.Sucesso, 'Deveria ser uma instancia da classe interna Sucesso');
        System.assertEquals(200, obterCodigoDeStatusDaRespostaAtual());
        System.assertEquals(true, resposta.sucesso, 'Não deveria ter retornado falha.');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem.');

    }

    @isTest
    public static void deveRetornarFalhaEStatusCode404SeAContaNaoForEncontrada(){
        configurarCenarioDeIntegracao();
        Account conta = TestUtils.criarConta(true);
        String idDeContaFalso = 'a1a0400ACCOUNTFAKE';
        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);
        Integer notaDoAtendimento = 9;
        Integer probabilidadeDeIndicacao = 10;

        Test.startTest();
        AvaliacaoDeAtendimentoURAController.Resposta resposta = AvaliacaoDeAtendimentoURAController.executar(idDeContaFalso, protocolo.Id, notaDoAtendimento, probabilidadeDeIndicacao);
        Test.stopTest();

        String mensagem = 'A conta `' + idDeContaFalso + '` não foi encontrada.';

        System.assert(resposta instanceOf AvaliacaoDeAtendimentoURAController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(404, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 404');

    }

    @isTest
    public static void deveRetornarFalhaEStatusCode404SeOProtocoloNaoForEncontrado(){
        configurarCenarioDeIntegracao();
        Account conta = TestUtils.criarConta(true);
        String idDeProtocoloFalso = '1a0400FAKEPROTOCOL';
        Integer notaDoAtendimento = 9;
        Integer probabilidadeDeIndicacao = 10;

        Test.startTest();
        AvaliacaoDeAtendimentoURAController.Resposta resposta = AvaliacaoDeAtendimentoURAController.executar(conta.Id, idDeProtocoloFalso, notaDoAtendimento, probabilidadeDeIndicacao);
        Test.stopTest();

        String mensagem = 'O protocolo `' + idDeProtocoloFalso + '` não foi encontrado.';

        System.assert(resposta instanceOf AvaliacaoDeAtendimentoURAController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(404, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 404');
    }

    @isTest
    public static void deveLancarUmaExcecaoSeAlgumErroForEncontrado(){
        configurarCenarioDeIntegracao();
        Account conta = TestUtils.criarConta(true);
        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);

        Test.startTest();
        AvaliacaoDeAtendimentoURAController.Resposta resposta = AvaliacaoDeAtendimentoURAController.executar(conta.Id, protocolo.Id, 10, 10);
        Test.stopTest();
        
        Log__c log = obterLogDeExcecao();

        String mensagem = 'A pesquisa de avaliação não foi encontrada.';

        System.assert(resposta instanceOf AvaliacaoDeAtendimentoURAController.Falha, 'Deveria ser uma instancia da classe interna Falha');
        System.assertEquals(false, resposta.sucesso, 'Não deveria ter retornado sucesso');
        System.assertEquals(mensagem, resposta.mensagem, 'Deveria ter retornado esta mensagem');
        System.assertEquals(500, obterCodigoDeStatusDaRespostaAtual(), 'Deveria ter retornado 500');
        System.assert(log != null, 'Deveria ter gerado um log de excecao');
        System.assert(log.Excecao__c.contains(mensagem), 'Deveria conter esta mensagem');
    }

    //métodos auxiliares
    private static void configurarCenarioDeIntegracao() {
        criarRequisicao();
        criarResposta();
    }

    private static void criarRequisicao() {
        RestRequest requisicao = new RestRequest(); 

        requisicao.requestURI = '/services/apexrest/v1/avaliacao-atendimento';
        requisicao.httpMethod = 'POST';
        RestContext.request = requisicao;
    }

    private static void criarResposta() {
        RestResponse resposta = new RestResponse();
        resposta.statusCode = 200;
        RestContext.response= resposta;
    }

    private static Integer obterCodigoDeStatusDaRespostaAtual () {
        return RestContext.response.statusCode;
    }

    private static void criarRegistros(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Protocolo__c protocolo = TestUtils.criarProtocolo(true, conta);
        Survey__c survey = TestUtils.criarSurveyTelefoniaEChat(true);
        List<Survey_Question__c> questions = new List<Survey_Question__c>();
        Survey_Question__c question;
        question = TestUtils.criarSurveyQuestion(false, survey.Id, PRIMEIRA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_NOTA_ATENDIMENTO, ORDER_NUMBER_1);
        questions.add(question);
        question = TestUtils.criarSurveyQuestion(false, survey.Id, SEGUNDA_PERGUNTA, IdExternoQuestion.ID_EXTERNO_QUESTAO_PROBABILIDADE_INDICACAO, ORDER_NUMBER_2);
        questions.add(question);
        insert questions;
    }

    private static Log__c obterLogDeExcecao() {
        return [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
    }
}