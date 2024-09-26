@IsTest
public class PopularPreviewMigracaoPlanoTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        insert basico;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 150);
        insert entradaPadrao;

        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        insert completo;

        PricebookEntry entradaPadrao2 = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), completo, 300);
        insert entradaPadrao2;

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaPadrao, 7);
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        Resgate__c resgateReserva = new Resgate__c();
        insert resgateReserva;

        Resgate__c resgateConversao = new Resgate__c();
        insert resgateConversao;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));

        ativos[0].Resgate__c = resgateReserva.Id;
        ativos[0].Status = 'Reservado';
        ativos[0].Valor_de_resgate__c = 100;

        ativos[1].Resgate__c = resgateConversao.Id;
        ativos[1].Status = 'Em conversão';
        ativos[1].Valor_de_resgate__c = 100;

        insert ativos;
    }

    @isTest 
    public static void deveCobrirClassePopularPreviewMigracaoPlanoTest() {
        Product2 basico = [SELECT Id FROM Product2 WHERE ProductCode = 'BASICODUPLO' LIMIT 1];
        Product2 completo = [SELECT Id FROM Product2 WHERE ProductCode = 'COMPLETODUPLO' LIMIT 1];

        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();
        
        PopularPreviewMigracaoPlano popularPreview = new PopularPreviewMigracaoPlano(sub);
        
        popularPreview.baseCalcProduto = new MigracaoPlanoBaseCalculo__b(
            ProdutoAtual__c = basico.Id,
            ProdutoNovo__c = completo.Id,
            PrecoListaAtual__c = 150,
            PrecoListaNovo__c = 300,
            Fator__c = 0,
            Peso__c = 0.6131
        );

        Test.startTest();
        popularPreview.executar();
        Test.stopTest();

        System.assertEquals(1500, popularPreview.precoTotalBrutoNovaAssinatura);
    }
}