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

	@testSetup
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
        
        Resgate__c resgate = TestUtils.criarResgate(carta);//
        insert resgate;
    }
    
    @isTest
    static void criarResgateDeCreditoTest() {
        Carta_de_Credito__c cartaCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
		ResgateDeCreditoFactory.ParametrosResgateCredito parametros = new ResgateDeCreditoFactory.ParametrosResgateCredito();
        
        parametros.cartaCredito = cartaCredito;
        parametros.resgate = resgate;
        parametros.precoDeListaProduto = PRECOLISTA;
        parametros.novaQntdContratada = QNTD_CONTRATADA;
        parametros.cicloAtual = CICLO_ATUAL;
        parametros.totalCiclos = TOTAL_CICLO;
        
		Test.startTest();
        Resgate_de_Credito__c resgateCredito = new ResgateDeCreditoFactory().criarResgateDeCredito(parametros);
        Test.stopTest();

        System.assertEquals(128.0, resgateCredito.Valor_resgatado__c);
        System.Assert(resgateCredito != null);
    }

    @isTest
    static void criarResgateDeCreditoParaDescontoManualTest(){
        Carta_de_Credito__c cartaCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
		ResgateDeCreditoFactory.ParametrosResgateCredito parametros = new ResgateDeCreditoFactory.ParametrosResgateCredito();

        parametros.cartaCredito = cartaCredito;
        parametros.resgate = resgate;

        Resgate_de_Credito__c resgateCredito = new ResgateDeCreditoFactory().criarResgateDeCreditoParaDescontoManual(parametros);

        insert resgateCredito;

        resgateCredito = [SELECT Id, Carta_de_Credito__c, Resgate__c FROM Resgate_de_Credito__c];

        System.assert(resgateCredito != null);
    }
    
     @isTest
    static void criarResgateDeCreditoParaReducaoTest() {
        Carta_de_Credito__c cartaCredito = TestUtils.oterPrimeiraCartaDeCreditoEncontrada();
        cartaCredito.Origem__c = CartaDeCreditoPickListsValues.REDUCAO_DIARIAS;
        
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        
		ResgateDeCreditoFactory.ParametrosResgateCredito parametros = new ResgateDeCreditoFactory.ParametrosResgateCredito();
        parametros.cartaCredito = cartaCredito;
        parametros.resgate = resgate;
        parametros.precoDeListaProduto = PRECOLISTA;
        parametros.novaQntdContratada = QNTD_CONTRATADA;
        parametros.cicloAtual = CICLO_ATUAL;
        parametros.totalCiclos = TOTAL_CICLO;
        
		Test.startTest();
        Resgate_de_Credito__c resgateCredito = new ResgateDeCreditoFactory().criarResgateDeCredito(parametros);
        Test.stopTest();
        
        System.assertEquals(128.0, resgateCredito.Valor_resgatado__c);
        System.Assert(resgateCredito != null);
    }
}