@isTest
public class ExtratoDiariasControllerTest {

    @TestSetup
    public static void criarDadosTesteConsulta() {
        TriggerFlow__c triggerFlow = new TriggerFlow__c();
        triggerFlow.Assinatura_Flow__c = true;
        triggerFlow.Contrato_Flow__c = false;
        insert triggerFlow;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.ADESAO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Isento_Taxa_Adesao__c = true;
        insert contratoPai;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(true, conta, basico, contratoFilho, linhaBasico);
    }

    @isTest
    public static void gerarExtratoDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        String base64 = ExtratoDiariasController.gerarExtrato(conta.Id, Date.today().addYears(-1), Date.today());

        System.assertEquals('RmFrZQ==', base64, 'Deveria ter montado essa string');
    }

    @isTest
    public static void gerarExtratoDaAssinaturaTest() {
        SBQQ__Subscription__c assBasico = TestUtils.obterPrimeiraAssinaturaEncontrada();

        String base64 = ExtratoDiariasController.gerarExtrato(assBasico.Id, Date.today().addYears(-1), Date.today());

        System.assertEquals('RmFrZQ==', base64, 'Deveria ter montado essa string');
    }

    @isTest
    public static void enviarEmailComExtratoDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Boolean enviadoComSucesso = ExtratoDiariasController.enviarEmail(conta.Id, Date.today().addYears(-1), Date.today());

        System.assertEquals(true, enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
    }

    @isTest
    public static void enviarEmailComExtratoDaAssinaturaTest() {
        SBQQ__Subscription__c assBasico = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Boolean enviadoComSucesso = ExtratoDiariasController.enviarEmail(assBasico.Id, Date.today().addYears(-1), Date.today());

        System.assertEquals(true, enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
    }

    @isTest
    public static void cenarioExcecaoAoEnviarEmailTest() {

        Contact contato = TestUtils.obterPrimeiroContatoEncontrado();
        contato.Email = null;
        update contato;

        Boolean enviadoComSucesso = ExtratoDiariasController.enviarEmail(contato.Id, Date.today().addYears(1), Date.today());

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assertEquals(false, enviadoComSucesso, 'Não deveria ter enviado o email com sucesso');
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    public static void cenarioExcecaoAoGerarExtratoTest() {
        String base64 = ExtratoDiariasController.gerarExtrato('erro', null, null);
        System.debug('base64: ' + base64);

        Log__c log = [SELECT Id, Excecao__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        System.debug('Log de excecao: ' + log);

        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }

    @isTest
    public static void enviarEmailComExtratoDeUmaUnicaAssinaturaPeloChatbotTest() {
        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();
        ConsultaAssinaturasBotUseCase.Assinatura assinatura = new ConsultaAssinaturasBotUseCase.Assinatura();
        assinatura.id = sub.Id;
        assinatura.nome = sub.name;
        assinatura.nomeProduto = sub.SBQQ__ProductName__c;
        assinatura.dataInicial = sub.SBQQ__StartDate__c.format().substringBefore(' ');
        assinatura.dataFinal = sub.SBQQ__EndDate__c.format().substringBefore(' ');

        ExtratoDiariasController.BotInputs input = new ExtratoDiariasController.BotInputs();
        input.assinatura = assinatura;
        input.tipoOperacao = 'UNICA';
        List<ExtratoDiariasController.BotInputs> inputs = new List<ExtratoDiariasController.BotInputs>{input};

        List<ExtratoDiariasController.BotOutputs> outputs = ExtratoDiariasController.iniciar(inputs);

        System.assert(outputs[0].enviadoComSucesso == true, 'Deveria ter enviado um e-mail');
    }

    @isTest
    public static void enviarEmailComExtratoDaContaPeloChatbotParaTodasAssinaturasAtivasTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada(); 
       
        ExtratoDiariasController.BotInputs input = new ExtratoDiariasController.BotInputs();
        input.contaId = conta.Id;
        input.tipoOperacao = 'TODAS'; 
        List<ExtratoDiariasController.BotInputs> inputs = new List<ExtratoDiariasController.BotInputs>{input};

        List<ExtratoDiariasController.BotOutputs> outputs = ExtratoDiariasController.iniciar(inputs);

        System.assert(outputs[0].enviadoComSucesso == true);
    }

    @isTest
    public static void cenarioExcecaoPeloChatbotTest() {
        List<ExtratoDiariasController.BotOutputs> outputs = ExtratoDiariasController.iniciar(new List<ExtratoDiariasController.BotInputs>());

        Log__c log = [SELECT Id, Excecao__c, Tipo__c FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];
        
        System.assert(outputs.isEmpty());
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    } 
}