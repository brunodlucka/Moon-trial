/**
 * @Author: Bruno
 * @Descrição: Classe utilizada para criacao de Carta de Credito
 * @Data: 10/05/2022
 */
@isTest
public class CartaDeCreditoFactoryTest {

    @testSetup
    static void criarDados() {
        Decimal valorInicial = 128.00;
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta,true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, QuotePickListsValues.ADESAO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        Id catalogoPadraoId = Test.getStandardPricebookId();

        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        insert bookBasico;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, false);
        contratoPai.Isento_Taxa_Adesao__c = true;
        insert contratoPai;

        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        insert assBasico;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Carta_de_Credito__c carta = TestUtils.criarCartaDeCredito(caso, valorInicial);
        carta.Conta__c = conta.Id;
        insert carta;
    }

    @isTest
    public static void deveGerarUmObjetoDeCartaDeCreditoDeCancelamentoComSucessoTest() {
        CartaDeCreditoFactory.Parametros parametros = montarParametrosCartaDeCreditoFactory();

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory(parametros).criarCartaDeCreditoParaCancelamento();
        Test.stopTest();

        System.assertEquals(CartaDeCreditoPickListsValues.CANCELAMENTO, carta.Origem__c, 'A carta de crédito deve ser de origem Cancelamento');
        System.assertEquals(100, carta.Valor_inicial__c, 'O valor inicial da carta deve ser o informado no parâmetro crédito');
    }

    @isTest
    public static void deveGerarUmObjetoDeCartaDeCreditoDeReducaoComSucessoTest() {
        CartaDeCreditoFactory.Parametros parametros = montarParametrosCartaDeCreditoFactory();

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory(parametros).criarCartaDeCreditoParaReducao();
        Test.stopTest();

        System.assertEquals(CartaDeCreditoPickListsValues.REDUCAO_DIARIAS, carta.Origem__c, 'A carta de crédito deve ser de origem Redução');
        System.assertEquals(100, carta.Valor_inicial__c, 'O valor inicial da carta deve ser o informado no parâmetro crédito');
    }

    @isTest
    public static void deveGerarUmObjetoDeCartaDeCreditoDeUpgradeComSucessoTest() {
        CartaDeCreditoFactory.Parametros parametros = montarParametrosCartaDeCreditoFactory();
        parametros.novaQntdContratada = 2;
        parametros.precoDeListaProduto = 300;
        parametros.ciclosRestantes = 8;

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory(parametros).criarCartaDeCreditoParaUpgradeDowngrade();
        Test.stopTest();

        System.assertEquals(CartaDeCreditoPickListsValues.UPGRADE_PLANO, carta.Origem__c, 'A carta de crédito deve ser de origem Upgrade');
        System.assertEquals(100, carta.Valor_inicial__c, 'O valor inicial da carta deve ser o informado no parâmetro crédito');
        System.assert(carta.ReconcileAmount_SAP__c > 0, 'O valor ReconcileAmount deve ser maior que 0');
    }

    private static CartaDeCreditoFactory.Parametros montarParametrosCartaDeCreditoFactory() {
        Case casoRelacionado = TestUtils.obterPrimeiroCasoEncontrado();

        CartaDeCreditoFactory.Parametros parametros = new CartaDeCreditoFactory.Parametros();
        parametros.caso = casoRelacionado;
        parametros.credito = 100;
        return parametros;
    }
}