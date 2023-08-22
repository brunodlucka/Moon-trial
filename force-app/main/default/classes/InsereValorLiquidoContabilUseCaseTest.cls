@isTest 
public class InsereValorLiquidoContabilUseCaseTest {
    
    @TestSetup
    static void setup(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        
        Product2 multa = TestUtils.criarProdutoMulta();

        List<Product2> listaProdutos = new List<Product2>{basico, multa};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, multa, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        				   linhaBasico.SBQQ__Renewal__c = false;
        				   linhaBasico.SBQQ__Existing__c = false;
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, multa, bookCompleto, 10);
                		   linhaCompleto.SBQQ__Renewal__c = false;
        				   linhaCompleto.SBQQ__Existing__c = false;
        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>{linhaBasico, linhaCompleto};
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, catalogoPadraoId, quote.Id, opp.Id);

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico};
        insert assinaturas;
    }

    @isTest
    static void atualizarSubscription() {
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Test.startTest();
        InsereValorLiquidoContabilUseCase.atualizarSubscription(assinatura.Id);
        Test.stopTest();
        
        SBQQ__Subscription__c assinaturaAtualizada = [SELECT Valor_liquido_contabil__c, Valor_Total_Liquido_da_Assinatura__c  FROM SBQQ__Subscription__c where Id =: assinatura.Id LIMIT 1];        
      
        System.assertEquals(assinaturaAtualizada.Valor_liquido_contabil__c, assinaturaAtualizada.Valor_Total_Liquido_da_Assinatura__c);
    }

    @isTest
    static void criarEventSubscription(){
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Contrato_Trigger__c = false;
        checkBoxTrigger.Contrato_Flow__c = false;
		checkBoxTrigger.Oportunidade_Trigger__c = false;
        checkBoxTrigger.SBQQ_Subscription_Trigger__c = true;
        insert checkBoxTrigger;

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        Contract contratoFilho = TestUtils.obterPrimeiroContratoEncontrado();
        SBQQ__QuoteLine__c linhaBasico = TestUtils.obterPrimeiraQuoteLineEncontrada();

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linhaBasico);
        
        Test.startTest();
        Test.enableChangeDataCapture();
        insert assinatura;
        Test.getEventBus().deliver();
        test.stopTest();

        SBQQ__Subscription__c assinaturaAtualizada = [SELECT Valor_liquido_contabil__c, Valor_Total_Liquido_da_Assinatura__c  FROM SBQQ__Subscription__c where Id =: assinatura.Id LIMIT 1];        
      
        System.assertEquals(assinaturaAtualizada.Valor_liquido_contabil__c, assinaturaAtualizada.Valor_Total_Liquido_da_Assinatura__c);
    }

}