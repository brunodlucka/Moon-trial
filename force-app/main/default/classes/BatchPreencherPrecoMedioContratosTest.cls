@isTest
public class BatchPreencherPrecoMedioContratosTest {
    @TestSetup
    static void makeData(){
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
        //SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>{assBasico};
        insert assinaturas;

        Item_de_manutencao__c item = new Item_de_manutencao__c();
        item.Conta__c = conta.Id;
        item.Assinatura__c = assinaturas[0].Id;
        item.RecordTypeId = ItemDeManutencaoTipoDeRegistro.MIGRACAO_ITEM_PRODUTO_VINDI;
        item.ValorEmAberto__c = 10;
        insert item;
    }

    @isTest 
    public static void testBatch(){
        Test.startTest();
            String query = 'SELECT Id, AccountId FROM Contract';
            Database.executeBatch(new BatchPreencherPrecoMedioContratos(),1);
            Database.executeBatch(new BatchPreencherPrecoMedioContratos(query),1);
        Test.stopTest();
    }
}