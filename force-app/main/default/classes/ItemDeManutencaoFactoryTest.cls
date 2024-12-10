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

        Item_de_manutencao__c itemDeManutencao;

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        factory.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, 7, 5, 300);
        itemDeManutencao = factory.obterItemDeManutencao();
        Test.stopTest();

        System.assertEquals(7, itemDeManutencao.CiclosTotais__c);
        System.assertEquals(5, itemDeManutencao.ValorPercentual__c);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDescontoManual() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();
        Carta_de_Credito__c carta = obterPrimeiraCarta();

        Item_de_manutencao__c itemDeManutencao;

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        factory.definirCartaDeCredito(carta.Id);
        factory.definirQuoteLineReferencia(assinatura.SBQQ__OriginalQuoteLine__c);
        factory.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_MANUAL, 3, 100, 300);
        itemDeManutencao = factory.obterItemDeManutencao();
        Test.stopTest();

        System.assertEquals(3, itemDeManutencao.CiclosTotais__c);
        System.assertEquals(100, itemDeManutencao.Valor__c);
    }

    @isTest
    public static void deveCriarItemDeManutencaoDeProrrogacao() {
        Case caso = obterPrimeiroCaso();
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Item_de_manutencao__c itemDeManutencao;

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        factory.definirItemDeProrrogacao(2, 270, 45, '12345');
        itemDeManutencao = factory.obterItemDeManutencao();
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