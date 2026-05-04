@isTest
public class AplicarDescontoAssinaturaUseCaseTest {

    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        Account conta = new Account();
        conta.Name = 'Teste';
        conta.Celular__c = '11987875454';
        insert conta;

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
        assinatura.SBQQ__ListPrice__c = 700;
        assinatura.SBQQ__NetPrice__c = 700;
        insert assinatura;

        TestUtils.criarAtivo(true, conta, produto, assinatura);
        TestUtils.criarAtivo(true, conta, produto, assinatura);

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
    public static void deveAtualizarValorDescontoAdicionalTotalNaAssinaturaTest() {
        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();
        Case caso = obterPrimeiroCaso();

        Test.startTest();
        ItemDeManutencaoFactory factory = new ItemDeManutencaoFactory(assinatura, caso);
        Item_de_manutencao__c itemDeManutencao = factory.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, 7, 500, 5, 71.42);
        insert itemDeManutencao;
        Test.stopTest();

        SBQQ__Subscription__c assinaturaComDesconto = [SELECT Id, DescontoAdicionalProvisao__c FROM SBQQ__Subscription__c LIMIT 1];

        System.assertEquals(500, assinaturaComDesconto.DescontoAdicionalProvisao__c);
    }

<<<<<<< HEAD
=======
    @isTest 
    public static void ativoCanceladoTeste(){
        Asset ativo = new Asset();
              ativo.Status = AssetPickListsValues.CANCELADO;

        SBQQ__Subscription__c assinatura = obterPrimeiraAssinatura();

        Test.startTest();
            AplicarDescontoAssinaturaUseCase.AplicarDescontoAssinatura aplicarDesconto = new AplicarDescontoAssinaturaUseCase.AplicarDescontoAssinatura(assinatura.Id);
            Boolean teste = aplicarDesconto.ativoCancelado(ativo);
        Test.stopTest();
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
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
}