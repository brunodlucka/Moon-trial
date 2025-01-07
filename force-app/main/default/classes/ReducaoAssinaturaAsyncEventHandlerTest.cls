@isTest
public class ReducaoAssinaturaAsyncEventHandlerTest {

    @TestSetup
    static void makeData() {
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(true, conta, produto, contratoFilho);
        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        
        PricebookEntry entradaTabelaPreco2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert entradaTabelaPreco2;

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, entradaTabelaPreco2, 7);
        insert linha;
    }

    @isTest
    public static void deveExecutarEventoDePlataformaReducaoAsyncTest() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        SBQQ__QuoteLine__c linha = TestUtils.obterPrimeiraQuoteLineEncontrada();

        ReducaoAsync__e event = new ReducaoAsync__e();
        event.Assinatura__c = assinatura.Id;
        event.Caso__c = caso.Id;
        event.QuoteLine__c = linha.Id;
        event.CiclosRestantes__c = 5;

        Test.startTest();
        Database.SaveResult saveResult = EventBus.publish(event);
        Test.stopTest();

        Assert.isTrue(saveResult.isSuccess());
    }
}