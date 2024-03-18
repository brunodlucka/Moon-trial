@isTest
public class EnviarContratoBotControllerTest {

    private static final String APPLICATION_PDF = 'application/pdf';

    @TestSetup
    public static void criarDadosTesteConsulta(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);
        Contract contratoFilho2 = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);
        insert new List<Contract>{contratoFilho, contratoFilho2};

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(true, conta, basico, contratoFilho, linhaBasico);

        Attachment anexo = TestUtils.criarAnexo(false, contratoFilho.Id, APPLICATION_PDF);
        Attachment anexo2 = TestUtils.criarAnexo(false, contratoFilho2.Id, APPLICATION_PDF);
        insert new List<Attachment>{anexo, anexo2};
    }

    @isTest
    public static void enviarEmailComAnexoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        EnviarContratoBotController.BotInputs input = new EnviarContratoBotController.BotInputs();
        input.contaId = conta.Id;
        List<EnviarContratoBotController.BotOutputs> outputs = EnviarContratoBotController.iniciar(new List<EnviarContratoBotController.BotInputs> { input });

        System.assertEquals(true, outputs[0].enviadoComSucesso, 'Deveria ter enviado o email');
    }

    @isTest
    public static void anexosNaoEncontradosTest() {
        List<Attachment> anexos = [SELECT Id, Name, Body, ParentId, ContentType FROM Attachment];
        delete anexos;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        EnviarContratoBotController.BotInputs input = new EnviarContratoBotController.BotInputs();
        input.contaId = conta.Id;
        List<EnviarContratoBotController.BotOutputs> outputs = EnviarContratoBotController.iniciar(new List<EnviarContratoBotController.BotInputs> { input });

        System.assertEquals(false, outputs[0].enviadoComSucesso, 'Não deveria ter enviado o email pois não existem anexos');
    }

    @isTest
    public static void cenarioExcecaoTest() {
        List<EnviarContratoBotController.BotOutputs> outputs = EnviarContratoBotController.iniciar(new List<EnviarContratoBotController.BotInputs>());

        Log__c log = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(outputs[0].enviadoComSucesso == null, 'A variável enviadoComSucesso deveria ser nula');
        System.assert(log != null, 'Deveria ter gerado um log de exceção');
    }
}