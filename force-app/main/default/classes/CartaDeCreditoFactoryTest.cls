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
    static void criarCartaCancelamentoCreditoTest() {
        Decimal saldo = 50.0;
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        CartaDeCreditoFactory.ParametrosCartaDeCredito parametros = new CartaDeCreditoFactory.ParametrosCartaDeCredito();
        parametros.caso = caso;
        parametros.precoDeListaProduto = 278;
        parametros.novaQntdContratada = 10; 
        parametros.ciclosRestantes = 11;
        parametros.assinaturaCancelada = assinatura;
        parametros.docEntryDiariasUtilizadas = '45697';
        parametros.transNumDiariasUtilizadas = '65221';
        parametros.transNumMulta = '16454';
        parametros.docEntryMulta = '99456';
        parametros.saldo = 200;
        parametros.valorPago = 300;
        parametros.totalMultas = 150;

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory().criarCartaDeCreditoParaCancelamentoCredito(parametros);
        Test.stopTest();

        System.assertEquals(carta.Origem__c, CartaDeCreditoPickListsValues.CANCELAMENTO);
    }
    
        @isTest
    static void criarCartaCancelamentoDebitoTest() {
        Decimal saldo = 50.0;
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        CartaDeCreditoFactory.ParametrosCartaDeCredito parametros = new CartaDeCreditoFactory.ParametrosCartaDeCredito();
        parametros.caso = caso;
        parametros.precoDeListaProduto = 278;
        parametros.novaQntdContratada = 10; 
        parametros.ciclosRestantes = 11;
        parametros.assinaturaCancelada = assinatura;
        parametros.docEntryDiariasUtilizadas = '45697';
        parametros.transNumDiariasUtilizadas = '65221';
        parametros.transNumMulta = '16454';
        parametros.docEntryMulta = '99456';
        parametros.saldo = 200;
        parametros.valorPago = 300;
        parametros.totalMultas = 150;

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory().criarCartaDeCreditoParaCancelamentoDebito(parametros);
        Test.stopTest();

        System.assertEquals(carta.Origem__c, CartaDeCreditoPickListsValues.CANCELAMENTO);
    }
    
    @isTest
    static void criarCartaReducaoTest() {
        Decimal credito = 50.0;
        Decimal preco = 126.0;
        Integer qndtDias = 2;
        Integer ciclos = 8;
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        CartaDeCreditoFactory.ParametrosCartaDeCredito parametros = new CartaDeCreditoFactory.ParametrosCartaDeCredito();
        parametros.caso = caso;
        parametros.credito = credito;
        parametros.precoDeListaProduto = preco;
        parametros.novaQntdContratada = qndtDias; 
        parametros.ciclosRestantes = ciclos;

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory().criarCartaDeCreditoParaReducao(parametros);
        Test.stopTest();

        System.assertEquals(carta.Origem__c, CartaDeCreditoPickListsValues.REDUCAO_DIARIAS, 'Deveria ter criado uma carta de origem redução');
    }

    @isTest
    static void criarCartaDeCreditoParaReducaoComValorReconcileAmountCalculadoTest() {
        Decimal credito = 50.0;
        Decimal preco = 126.0;
        Integer qndtDias = 2;
        Integer ciclos = 8;
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        CartaDeCreditoFactory.ParametrosCartaDeCredito parametros = new CartaDeCreditoFactory.ParametrosCartaDeCredito();
        parametros.caso = caso;
        parametros.credito = credito;
        parametros.precoDeListaProduto = preco;
        parametros.novaQntdContratada = qndtDias; 
        parametros.ciclosRestantes = ciclos;

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory().criarCartaDeCreditoParaReducaoComValorReconcileAmountCalculado(parametros);
        Test.stopTest();

        System.assertEquals(carta.Origem__c, CartaDeCreditoPickListsValues.REDUCAO_DIARIAS, 'Deveria ter criado uma carta de origem redução');
        System.assertEquals(50.0, carta.ReconcileAmount_SAP__c, 'O valor do campo ReconcileAmount__SAP__c deveria ser 50.0');
    }

    @isTest
    static void criarCartaUpgradeTest() {
        Decimal credito = 50.0;
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        CartaDeCreditoFactory.ParametrosCartaDeCredito parametros = new CartaDeCreditoFactory.ParametrosCartaDeCredito();
        parametros.credito = credito;
        parametros.caso = caso;

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory().criarCartaDeCreditoParaUpgradeDowngrade(parametros);
        Test.stopTest();

        System.assertEquals(carta.Origem__c, CartaDeCreditoPickListsValues.UPGRADE_PLANO);
    }

    @isTest
    static void criarCartaDeCreditoParaUpgradeComValorReconcileAmountCalculadoTest() {
        Decimal credito = 50.0;
        Decimal preco = 126.0;
        Integer qndtDias = 2;
        Integer ciclos = 8;
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        CartaDeCreditoFactory.ParametrosCartaDeCredito parametros = new CartaDeCreditoFactory.ParametrosCartaDeCredito();
        parametros.caso = caso;
        parametros.credito = credito;
        parametros.precoDeListaProduto = preco;
        parametros.novaQntdContratada = qndtDias; 
        parametros.ciclosRestantes = ciclos;

        Test.startTest();
        Carta_de_Credito__c carta = new CartaDeCreditoFactory().criarCartaDeCreditoParaUpgradeDowngradeComValorReconcileAmountCalculado(parametros);
        Test.stopTest();

        System.assertEquals(carta.Origem__c, CartaDeCreditoPickListsValues.UPGRADE_PLANO, 'Deveria ter criado uma carta de origem upgrade');
        System.assertEquals(50.0, carta.ReconcileAmount_SAP__c, 'O valor do campo ReconcileAmount__SAP__c deveria ser 50.0');
    }
}