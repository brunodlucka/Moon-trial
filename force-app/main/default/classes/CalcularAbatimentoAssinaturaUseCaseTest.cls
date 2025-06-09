@isTest
public class CalcularAbatimentoAssinaturaUseCaseTest {
        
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

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry book = TestUtils.criarPricebookEntry(catalogoPadraoId, produto, 300.90);
        insert book;

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(quote, produto, book, 7);
        insert linhaCotacao;

        assinatura.SBQQ__OriginalQuoteLine__c = linhaCotacao.Id;
        assinatura.SBQQ__QuoteLine__c = linhaCotacao.Id;
        update assinatura;
    }

    @isTest
    public static void deveCalcularAbatimentoDeAssinaturaComItensDeManutencaoComSucessoTest() {
        SBQQ__QuoteLine__c linha = TestUtils.obterPrimeiraQuoteLineEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Decimal credito = 2000;
        Integer ciclosRestantes = 1;
        Decimal valorMulta = 150;
        Integer novaQuantidadeDiarias = 5;

        CalcularAbatimentoAssinaturaUseCase useCase;

        Test.startTest();
        try {
            useCase = new CalcularAbatimentoAssinaturaUseCase(linha, null, caso, credito, ciclosRestantes, valorMulta, novaQuantidadeDiarias, null);
            useCase.executar();
        } catch (Exception ex) {
            System.debug('Exception CalcularAbatimento >>>>> ');
            System.debug(ex.getMessage());
            System.debug(ex.getStackTraceString());
        }

        Test.stopTest();

        System.assert(useCase.itemDeManutencaoAbatimentoMensalidadeProdutoAtual.ValorTotal__c > 0);
        System.assert(useCase.itemDeManutencaoAbatimentoMulta.ValorTotal__c > 0);
    }
}