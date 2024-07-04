/**
 * @Author: Bruno
 * @Descrição: Classe utilizada para criacao de Carta de Credito
 * @Data: 10/05/2022
 */

@isTest
public class ResgateDeCreditoFactoryTest {
    public static final Decimal PRECOLISTA = 300;
    public static final Integer QNTD_CONTRATADA = 2;
    public static final Integer CICLO_ATUAL = 4;
    public static final Integer TOTAL_CICLO = 12;

	@TestSetup
    static void criarDados() {
        Decimal valorInicial = 128.00;
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta,true);

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        
        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, valorInicial);
        carta.Conta__c = conta.Id;
        insert carta;
        
        Resgate__c resgate = TestUtils.criarResgate(carta);
        insert resgate;
    }

    @isTest
    public static void deveCriarResgateDeCreditoComSucessoTest() {
        Carta_de_Credito__c carta = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        ResgateDeCreditoFactory.Parametros parametros = new ResgateDeCreditoFactory.Parametros();
        parametros.cartaCredito = carta;
        parametros.resgate = resgate;
        parametros.valorResgatado = 100;

        Test.startTest();
        Resgate_de_Credito__c resgateDeCredito = new ResgateDeCreditoFactory(parametros).criarResgateDeCredito();
        Test.stopTest();

        System.assertEquals(100, resgateDeCredito.Valor_resgatado__c, 'O valor resgatado deve ser o informado');
    }

    @isTest
    public static void deveCalcularValorComCreditoMenorParaUpgradeDowngradeComSucessoTest() {
        Carta_de_Credito__c carta = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        ResgateDeCreditoFactory.Parametros parametros = new ResgateDeCreditoFactory.Parametros();
        parametros.cartaCredito = carta;
        parametros.resgate = resgate;

        Test.startTest();
        Decimal valorCalculado = new ResgateDeCreditoFactory(parametros).calcularValorParaUpgradeDowngrade(PRECOLISTA, QNTD_CONTRATADA, 100, TOTAL_CICLO - CICLO_ATUAL);
        Test.stopTest();

        System.assertEquals(100, valorCalculado, 'O valor retornado deve ser o valor de crédito');
    }

    @isTest
    public static void deveCalcularValorComCreditoMaiorParaUpgradeDowngradeComSucessoTest() {
        Carta_de_Credito__c carta = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        ResgateDeCreditoFactory.Parametros parametros = new ResgateDeCreditoFactory.Parametros();
        parametros.cartaCredito = carta;
        parametros.resgate = resgate;

        Test.startTest();
        Decimal valorCalculado = new ResgateDeCreditoFactory(parametros).calcularValorParaUpgradeDowngrade(PRECOLISTA, QNTD_CONTRATADA, 1000, TOTAL_CICLO - CICLO_ATUAL);
        Test.stopTest();

        System.assertEquals(600, valorCalculado, 'O valor retornado deve ser o preço lista * nova quantidade contratada');
    }
}