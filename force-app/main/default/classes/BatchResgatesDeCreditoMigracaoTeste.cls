@isTest
public class BatchResgatesDeCreditoMigracaoTeste {
    @TestSetup
    static void makeData(){

        Account conta = TestUtils.criarConta(false);
        insert conta;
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
        
        Item_de_manutencao__c itemAbatimentoMensalidade = new Item_de_manutencao__c(
        Assinatura__c = assBasico.Id,
        Conta__c = assBasico.SBQQ__Account__c,
        QuoteLine__c = assBasico.SBQQ__QuoteLine__c,
        RecordTypeId = ItemDeManutencaoTipoDeRegistro.ABATIMENTO_MENSALIDADE,
        DataCriacaoVindi__c = System.Today().addDays(1),
        ValorTotal__c = 500);
        insert itemAbatimentoMensalidade;

        Carta_de_Credito__c carta = new Carta_de_Credito__c();
        carta.Conta__c = conta.Id;
        carta.Valor_inicial__c = 600;
        carta.Data_de_emissao__c = System.today();
        insert carta;

    }

    @isTest 
    static void testeViaBatch(){
        Test.startTest();
            Database.executeBatch(new BatchResgatesDeCreditoMigracao(), 1);
        Test.stopTest();
    }
}