@isTest
public class UpgradePlanoComunidadeUseCaseTest {

    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        PricebookEntry entrada = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200.0);
        insert entrada;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void deveRealizarUpgradePlanoPelaComunidadeTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        PricebookEntry pbEntry = [SELECT Id FROM PricebookEntry LIMIT 1];

        UpgradePlanoAbstract.UpgradePlanoParametros parametros = new UpgradePlanoAbstract.UpgradePlanoParametros();
        parametros.assinaturaId = assinatura.Id;
        parametros.casoId = caso.Id;
        parametros.novoPlanoId = pbEntry.Id;
        parametros.contaId = assinatura.SBQQ__Account__c;
        parametros.credito = 300;
        parametros.totalCiclos = 12;
        parametros.cicloAtual = 1;
        parametros.mensalidadePlanoUpgrade = 450;
        parametros.quantidadeDiariasUpgrade = 4;
        parametros.diariasRestantesContratadasDoPlanoAtual = 3;
        parametros.assinaturaEscolhida = 'Assinatura Atual';

        Test.startTest();
        UpgradePlanoComunidadeUseCase useCase = new UpgradePlanoComunidadeUseCase(parametros);
        useCase.executar();
        Test.stopTest();

        SBQQ__Quote__c cotacaoUpgrade = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c = 'Upgrade de Plano' LIMIT 1];

        System.assertNotEquals(null, cotacaoUpgrade);
    }

    @isTest
    public static void deveFalharUpgradePlanoPelaComunidadeTest() {
        UpgradePlanoAbstract.UpgradePlanoParametros parametros = new UpgradePlanoAbstract.UpgradePlanoParametros();

        Test.startTest();
        UpgradePlanoComunidadeUseCase.UpgradePlanoComunidade useCase = new UpgradePlanoComunidadeUseCase.UpgradePlanoComunidade(parametros);
        useCase.executar();
        Test.stopTest();

        List<Log__c> logs = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(!logs.isEmpty());
    }

    @isTest
    public static void deveFalharChamadaDeIntegracaoTest() {
        UpgradePlanoAbstract.UpgradePlanoParametros parametros = new UpgradePlanoAbstract.UpgradePlanoParametros();

        Test.startTest();
        UpgradePlanoComunidadeUseCase useCase = new UpgradePlanoComunidadeUseCase(parametros);
        useCase.iniciarProcessosPorIntegracao();
        Test.stopTest();

        List<Log__c> logs = [SELECT Id FROM Log__c WHERE Tipo__c =: LogTipo.EXCECAO];

        System.assert(!logs.isEmpty());
    }
}