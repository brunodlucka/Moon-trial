@isTest
public class ExtratoDiariasUseCaseTest {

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

        String base64 = new ExtratoDiariasUseCase(conta.Id, Date.today(), Date.today()).gerarExtrato();

        System.assertEquals('RmFrZQ==', base64, 'Deveria ter montado essa string');
    }

    @isTest
    public static void gerarExtratoDaAssinaturaTest() {
        SBQQ__Subscription__c assBasico = TestUtils.obterPrimeiraAssinaturaEncontrada();

        String base64 = new ExtratoDiariasUseCase(assBasico.Id, Date.today(), Date.today()).gerarExtrato();

        System.assertEquals('RmFrZQ==', base64, 'Deveria ter montado essa string');
    }

    @isTest
    public static void enviarEmailComExtratoDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Boolean enviadoComSucesso = new ExtratoDiariasUseCase(conta.Id, Date.today(), Date.today()).enviarEmail();

        System.assertEquals(true, enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
    }

    @isTest
    public static void enviarEmailComExtratoDaAssinaturaTest() {
        SBQQ__Subscription__c assBasico = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Boolean enviadoComSucesso = new ExtratoDiariasUseCase(assBasico.Id, Date.today(), Date.today()).enviarEmail();

        System.assertEquals(true, enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
    }

    @isTest
    public static void enviarDiariasDeTodasAsAssinaturasAtivasDaContaTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Boolean enviadoComSucesso = new ExtratoDiariasUseCase().enviarDiariasDeTodasAsAssinaturasAtivasDa(conta);

        System.assertEquals(true, enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
    }

    @isTest
    public static void enviarDiariasDeUmaAssituraPeloChatbotTest() {
        SBQQ__Subscription__c assBasico = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Boolean enviadoComSucesso = new ExtratoDiariasUseCase().enviarDiariasDeUmaAssinatura(assBasico.Id);

        System.assertEquals(true, enviadoComSucesso, 'Deveria ter enviado o email com sucesso');
    }
}