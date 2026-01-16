@isTest
public class ItemDeManutencaoFactoryTest {

    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        Account conta = new Account();
        conta.Name = 'Teste';
        conta.Celular__c = '11987875454';
        insert conta;

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        insert carta;

        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        quote.SBQQ__Account__c = conta.Id;
        insert quote;

        SBQQ__QuoteLine__c quoteline = new SBQQ__QuoteLine__c();
        quoteLine.SBQQ__Quote__c = quote.Id;
        quoteLine.SBQQ__Product__c = produto.Id;
        quoteLine.SBQQ__PricebookEntryId__c = Test.getStandardPricebookId();
        quoteLine.SBQQ__Quantity__c  = 7;
        quoteLine.SBQQ__ListPrice__c = 700;
        quoteLine.SBQQ__NetPrice__c = 700;
        insert quoteLine;

        SBQQ__Subscription__c assinatura = new SBQQ__Subscription__c();
        assinatura.SBQQ__Account__c = conta.Id;
        assinatura.SBQQ__OriginalQuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__QuoteLine__c = quoteLine.Id;
        assinatura.SBQQ__Quantity__c = 7;
        insert assinatura;

        Administracao_de_Assuntos__c admAssunto = new Administracao_de_Assuntos__c();
        admAssunto.Name = 'Teste';
        admAssunto.Status_inicial__c = 'Novo';
        admAssunto.Segmentacao_URA__c = 'Ouvidoria';
        insert admAssunto;

        Case caso = new Case();
        caso.AccountId = conta.Id;
        caso.Assunto__c = admAssunto.Id;
        insert caso;
    }
    
    @isTest
    public static void deveCriarItemDeManutencaoDescontoRetencao() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, 10, 1000, 5, 100);
        Test.stopTest();

        System.assertEquals(10, itemDeManutencao.CiclosTotais__c);
        System.assertEquals(5, itemDeManutencao.ValorPercentual__c);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeAbatimento() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeAbatimento(ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE, 10, 1000, 100);
        Test.stopTest();

        System.assertEquals(10, itemDeManutencao.CiclosTotais__c);
        System.assertEquals(100, itemDeManutencao.Valor__c);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeMulta() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeMulta(10, 1000, 5);
        Test.stopTest();

        System.assertEquals(10, itemDeManutencao.CiclosTotais__c);
        System.assertEquals(100, itemDeManutencao.Valor__c);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeValoresPagos() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemValoresPagos(2000, 1, 5, 300);
        Test.stopTest();

        System.assertEquals(1, itemDeManutencao.CiclosTotais__c);
        System.assertEquals(300, itemDeManutencao.Valor__c);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeMultaDeCancelamento() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeMultaDeCancelamento(100);
        Test.stopTest();

        System.assertEquals(100, itemDeManutencao.ValorTotal__c);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeDiariasUtilizadas() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeDiariasUtilizadas(2, 100, 10, 12);
        Test.stopTest();

        System.assertEquals(200, itemDeManutencao.ValorTotal__c);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.DIARIAS_UTILIZADAS, itemDeManutencao.RecordTypeId);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeEstornoDiariasUtilizadas() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeEstornoDeDiariasUtilizadas(3, 100, 10, 12);
        Test.stopTest();

        System.assertEquals(300, itemDeManutencao.ValorTotal__c);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.ESTORNO_DIARIAS_UTILIZADAS, itemDeManutencao.RecordTypeId);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeDiariasNaoUtilizadas() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeDiariasNaoUtilizadas(4, 100, 10, 12);
        Test.stopTest();

        System.assertEquals(400, itemDeManutencao.ValorTotal__c);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.DIARIAS_NAO_UTILIZADAS, itemDeManutencao.RecordTypeId);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeDiariasReduzidas() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDiariasReduzidas(100, 5, 10, 12);
        Test.stopTest();

        System.assertEquals(500, itemDeManutencao.ValorTotal__c);
        System.assertEquals(ItemDeManutencaoTipoDeRegistro.DIARIAS_REDUZIDAS, itemDeManutencao.RecordTypeId);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeProrrogacao() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeProrrogacao(2, 270, 45, '12345');
        Test.stopTest();

        System.assertEquals(2, itemDeManutencao.CiclosTotais__c);
        System.assertEquals(270, itemDeManutencao.ValorTotal__c);
    }

    private static Case obterPrimeiroCaso() {
        return [SELECT Id, Assunto__c FROM Case LIMIT 1];
    }

    private static SBQQ__Subscription__c obterPrimeiraAssinatura() {
        return [SELECT Id, 
                        SBQQ__Account__c, 
                        SBQQ__OriginalQuoteLine__c, 
                        SBQQ__QuoteLine__c 
                FROM SBQQ__Subscription__c LIMIT 1];
    }

    private static Carta_de_Credito__c obterPrimeiraCarta() {
        return [SELECT Id, Conta__c FROM Carta_de_Credito__c LIMIT 1];
    }
}