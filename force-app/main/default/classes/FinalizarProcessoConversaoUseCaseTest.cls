@isTest
public class FinalizarProcessoConversaoUseCaseTest {

    @TestSetup
    public static void criarDadosTest() {
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        Product2 completo = TestUtils.criarProdutoCompletoDuplo();
        completo.Valor_Maximo__c = 271.26;
        Product2 produtoConversao = TestUtils.criarProdutoTaxaDeConversao();
        List<Product2> listaProdutos = new List<Product2>{basico, completo, produtoConversao};
        insert listaProdutos;

        List<PricebookEntry> entradasPadrao = new List<PricebookEntry>();
        Id catalogoPadraoId = Test.getStandardPricebookId();
        PricebookEntry bookBasico = TestUtils.criarPricebookEntry(catalogoPadraoId, basico, 300.90);
        entradasPadrao.add(bookBasico);
        PricebookEntry bookCompleto = TestUtils.criarPricebookEntry(catalogoPadraoId, completo, 500.90);
        entradasPadrao.add(bookCompleto);
        insert entradasPadrao;

        List<SBQQ__QuoteLine__c> linhas = new List<SBQQ__QuoteLine__c>();
        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, bookBasico, 7);
        SBQQ__QuoteLine__c linhaCompleto = TestUtils.criarLinhaDeCotacao(quote, completo, bookCompleto, 10);
        linhas.add(linhaBasico);
        linhas.add(linhaCompleto);
        insert linhas;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, Test.getStandardPricebookId(), quote.Id, opp.Id);

        List<SBQQ__Subscription__c> assinaturas = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        SBQQ__Subscription__c assCompleto = TestUtils.criarAssinatura(false, conta, completo, contratoFilho, linhaCompleto);
        assinaturas.add(assBasico);
        assinaturas.add(assCompleto);
        insert assinaturas;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        ativos.add(TestUtils.criarAtivo(false, conta, completo, assCompleto));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        Resgate__c resgate = TestUtils.criarResgate(false, conta, caso);
        resgate.IdVindiFatura__c = null;
        resgate.Credito_convertido__c = 0;
        insert resgate;

        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(false, resgate);
        itemResgate.Valor__c = 1;
        insert itemResgate;

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Resgate_Trigger__c = true;
        insert checkBoxTrigger;

        Empresa__c valorParametrizado = new Empresa__c();
        valorParametrizado.Name = 'DiferencaValorConversaoDiarias';
        valorParametrizado.Valor__c = '5';
        insert valorParametrizado;
    }

    @isTest
    public static void resgateAtualizadoParaAguardandoPagamentoEDiferencaMenorQueValorParametrizadoDeveFinalizarResgate_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        List<Asset> assets = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c FROM Asset];
        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.EM_CONVERSAO;
            asset.Resgate__c = resgate.Id;
        }
        update assets;

        Test.startTest();
        resgate.Status__c = ResgatePickListsValues.AGUARDANDO_PAGAMENTO;
        update resgate;
        Test.stopTest();

        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        assets = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c FROM Asset];
        Case caso = [SELECT Id, CaseNumber, AccountId, Status FROM Case];

        System.assert(resgate.Status__c == ResgatePickListsValues.CONCLUIDO, 'Deveria ter alterado o resgate para concluído');
        System.assert(assets[0].Status == AssetPickListsValues.CONVERTIDO, 'Deveria ter alterado o asset para convertido');
        System.assert(caso.Status == CasePickListsValues.FINALIZADO, 'Deveria ter alterado o caso para finalizado');
    }

    @isTest
    public static void assetsSemVinculoAoResgateAtualizadoNaoDevemTerSeusStatusAlterados_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        List<Asset> assets = [SELECT Id, AccountId, Name, Status, Resgate__c, SBQQ__CurrentSubscription__c FROM Asset];
        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.DISPONIVEL;
            asset.Resgate__c = null;
        }
        update assets;

        Test.startTest();
        resgate.Status__c = ResgatePickListsValues.AGUARDANDO_PAGAMENTO;
        update resgate;
        Test.stopTest();

        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        assets = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c FROM Asset];
        Case caso = [SELECT Id, CaseNumber, AccountId, Status FROM Case];

        System.assert(resgate.Status__c == ResgatePickListsValues.CONCLUIDO, 'Deveria ter alterado o resgate para concluído');
        System.assert(assets[0].Status == AssetPickListsValues.DISPONIVEL, 'Deveria ter mantido o asset como disponível');
        System.assert(caso.Status == CasePickListsValues.FINALIZADO, 'Deveria ter alterado o caso para finalizado');
    }

    @isTest
    public static void naoDevePermitirConversaoDeDiarias() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        List<Asset> assets = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c FROM Asset];
        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.EM_CONVERSAO;
            asset.Resgate__c = resgate.Id;
        }
        update assets;        

        try {
            resgate.Status__c = ResgatePickListsValues.AGUARDANDO_PAGAMENTO;
            resgate.Credito_convertido__c = 1000;
            update resgate;
        } catch (Exception ex) {
            Boolean expectedExceptionThrown =  ex.getMessage().contains('Atenção! Foram convertidas mais diárias que o necessário.') ? true : false;
            System.assertEquals(expectedExceptionThrown, true);            
        }
    }
}