@isTest
public class CartaDeCreditoRepositoryTest {
    public static Account criarConta () {
        Account conta = TestUtils.criarConta(false);
    
        conta.Type = AccountPickListsValues.CLIENTE;
        conta.Name = 'João da Silva';
        conta.Celular__c = '11988776655';

        return conta;
    }

    private static Carta_de_Credito__c criarCartaDeCredito (Id idDaConta) {
        Carta_de_Credito__c cartaDeCredito = new Carta_de_Credito__c();

        cartaDeCredito.Conta__c = idDaConta;

        return cartaDeCredito;
    }

    @isTest
    private static void deveEncontrarCartaDeCreditoPeloId () {
        Account conta = criarConta();

        insert conta;

        Carta_de_Credito__c cartaDeCredito = criarCartaDeCredito(conta.Id);

        insert cartaDeCredito;

        CartaDeCreditoRepository repositorioDeCartaDeCredito = new CartaDeCreditoRepository();
        
        Carta_de_Credito__c cartaDeCreditoEncontrada = repositorioDeCartaDeCredito.obterPorId(cartaDeCredito.Id);

        System.assertEquals(cartaDeCredito.Id, cartaDeCreditoEncontrada.Id);
    }

    @isTest
    private static void deveEncontrarCartasDeCreditoPelosId () {
        Integer quantidadeDeCartasDeCredito = 3;

        Account conta = criarConta();

        insert conta;

        List<Carta_de_Credito__c> cartasDeCredito = new List<Carta_de_Credito__c>();

        for (Integer index = 0; index < quantidadeDeCartasDeCredito; index++) {
            Carta_de_Credito__c cartaDeCredito = criarCartaDeCredito(conta.Id);

            cartasDeCredito.add(cartaDeCredito);
        }

        insert cartasDeCredito;

        List<Id> idsDasCartasDeCredito = new List<Id>();

        for (Carta_de_Credito__c cartaDeCredito : cartasDeCredito) {
            idsDasCartasDeCredito.add(cartaDeCredito.Id);
        }

        CartaDeCreditoRepository repositorioDeCartaDeCredito = new CartaDeCreditoRepository();
        
        List<Carta_de_Credito__c> cartasDeCreditoEncontradas = repositorioDeCartaDeCredito.obterPorIds(idsDasCartasDeCredito);

        System.assertEquals(quantidadeDeCartasDeCredito, cartasDeCreditoEncontradas.size());

        for (Carta_de_Credito__c cartaDeCreditoEncontrada : cartasDeCreditoEncontradas) {
            System.assert(idsDasCartasDeCredito.contains(cartaDeCreditoEncontrada.Id));
        }
    }

    @isTest
    public static void obterCartasSemVinculoSAPTest() {
        Account conta = criarConta();

        insert conta;

        Carta_de_Credito__c cartaDeCredito = criarCartaDeCredito(conta.Id);

        insert cartaDeCredito;

        CartaDeCreditoRepository repositorioDeCartaDeCredito = new CartaDeCreditoRepository();
        
        List<Carta_de_Credito__c> cartasDeCreditoEncontradas = repositorioDeCartaDeCredito.obterCartasSemVinculoSAP();

        System.assert(!cartasDeCreditoEncontradas.isEmpty());
    }

    @isTest
    public static void obterValorTotalDeCartaDeCreditoPorAssinaturaTest() {
        Account conta = criarConta();
        insert conta;

        Carta_de_Credito__c cartaDeCredito = criarCartaDeCredito(conta.Id);
        insert cartaDeCredito;

        SBQQ__Subscription__c sub = new SBQQ__Subscription__c();
        sub.SBQQ__Quantity__c = 7;
        insert sub;

        Test.startTest();
        AggregateResult[] resultQuery = new CartaDeCreditoRepository().obterValorTotalCartaDeCreditoPorAssinatura(sub.Id);
        Test.stopTest();

        System.assert(resultQuery == null || resultQuery[0].get('valorTotal') == null);
    }

    @isTest
    public static void obterCartaDeCreditoPorIdDeCasoTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Carta_de_Credito__c cc = new CartaDeCreditoRepository().obterCartaDeCreditoPorIdDeCaso(caso.Id);
        System.assertEquals(null, cc);
    }
}