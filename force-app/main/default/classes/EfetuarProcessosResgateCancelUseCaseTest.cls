@isTest
public class EfetuarProcessosResgateCancelUseCaseTest {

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
        insert resgate;

        Item_de_resgate__c itemResgate = TestUtils.criarItemDeResgate(false, resgate);
        itemResgate.Valor__c = 1;
        insert itemResgate;

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Resgate_Trigger__c = true;
        insert checkBoxTrigger;
    }

    @isTest
    public static void resgateCanceladoDeveDesvicularTodosOsAssetsEmConversaoRelacionados_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        List<Asset> assetsBasico = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, ProductCode, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                                        FROM Asset WHERE ProductCode =: 'BASICODUPLO'];
        for(Asset assetBasico : assetsBasico) {
            assetBasico.Status = AssetPickListsValues.EM_CONVERSAO;
            assetBasico.Resgate__c = resgate.Id;
        }
        update assetsBasico;

        Resgate__c resgate2 = TestUtils.criarResgate(false, conta, caso);
        resgate2.IdVindiFatura__c = null;
        insert resgate2;

        List<Asset> assetsCompleto = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, ProductCode, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                                        FROM Asset WHERE ProductCode =: 'COMPLETODUPLO'];

        for(Asset assetCompleto : assetsCompleto) {
            assetCompleto.Status = AssetPickListsValues.EM_CONVERSAO;
            assetCompleto.Resgate__c = resgate2.Id;
        }
        update assetsCompleto;

        resgate.Status__c = ResgatePickListsValues.CANCELADO;
        update resgate;

        assetsBasico = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, ProductCode, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                            FROM Asset WHERE ProductCode =: 'BASICODUPLO'];
        for(Asset assetBasico : assetsBasico) {
            System.assert(assetBasico.Resgate__c == null, 'Deveria ter retirado o vínculo do Asset Basico');
            System.assert(assetBasico.Status == AssetPickListsValues.DISPONIVEL, 'Deveria ter retornado o status do Asset Basico para disponível');
        }

        assetsCompleto = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, ProductCode, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                            FROM Asset WHERE ProductCode =: 'COMPLETODUPLO'];
        for (Asset assetCompleto : assetsCompleto) {
            System.assert(assetCompleto.Resgate__c == resgate2.Id, 'Deveria manter o vínculo do Asset Completo pois o resgate 2 NÃO foi cancelado');
            System.assert(assetCompleto.Status == AssetPickListsValues.EM_CONVERSAO, 'Deveria manter o Status do Asset Completo em Conversão pois o resgate 2 NÃO foi cancelado');
        }
    }

    @isTest
    public static void resgateCanceladoDeveDesvicularTodosOsAssetsReservadosRelacionados_Test() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        List<Asset> assetsBasico = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, ProductCode, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                                        FROM Asset WHERE ProductCode =: 'BASICODUPLO'];
        for(Asset assetBasico : assetsBasico) {
            assetBasico.Status = AssetPickListsValues.RESERVADO;
            assetBasico.Resgate__c = resgate.Id;
        }
        update assetsBasico;
        
        Resgate__c resgate2 = TestUtils.criarResgate(false, conta, caso);
        resgate2.IdVindiFatura__c = null;
        insert resgate2;

        List<Asset> assetsCompleto = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, ProductCode, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                                        FROM Asset WHERE ProductCode =: 'COMPLETODUPLO'];

        for(Asset assetCompleto : assetsCompleto) {
            assetCompleto.Status = AssetPickListsValues.RESERVADO;
            assetCompleto.Resgate__c = resgate2.Id;
        }
        update assetsCompleto;
        
        resgate.Status__c = ResgatePickListsValues.CANCELADO;
        update resgate;

        assetsBasico = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, ProductCode, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                            FROM Asset WHERE ProductCode =: 'BASICODUPLO'];
        for(Asset assetBasico : assetsBasico) {
            System.assert(assetBasico.Resgate__c == null);
            System.assert(assetBasico.Status == AssetPickListsValues.DISPONIVEL);
        }

        assetsCompleto = [SELECT Id, AccountId, Name, Status, Data_de_Utilizacao__c, Resgate__c, ProductCode, SBQQ__CurrentSubscription__c, Price, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c 
                            FROM Asset WHERE ProductCode =: 'COMPLETODUPLO'];
        for (Asset assetCompleto : assetsCompleto) {
            System.assert(assetCompleto.Resgate__c == resgate2.Id);
            System.assert(assetCompleto.Status == AssetPickListsValues.RESERVADO);
        }
    }

    @isTest
    public static void resgateCanceladoDeveExcluirResgatesDeCreditoVinculado_Test() {
        Resgate__c resgate = TestUtils.obterPrimeiroResgateEncontrado();

        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        Carta_de_Credito__c carta1 = TestUtils.criarCartaDeCredito(caso, 200);
        insert carta1;

        Carta_de_Credito__c carta2 = TestUtils.criarCartaDeCredito(caso, 200);
        insert carta2;

        Carta_de_Credito__c carta3 = TestUtils.criarCartaDeCredito(caso, 200);
        insert carta3;

        Resgate_de_Credito__c resgate1 = TestUtils.criarResgateDeCredito(resgate, carta1, conta, 200, true);
        Resgate_de_Credito__c resgate2 = TestUtils.criarResgateDeCredito(resgate, carta2, conta, 200, true);
        Resgate_de_Credito__c resgate3 = TestUtils.criarResgateDeCredito(resgate, carta3, conta, 200, true);        
        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        System.assertEquals(600, resgate.Resgates_de_credito__c);

        resgate.Status__c = ResgatePickListsValues.CANCELADO;
        update resgate;

        resgate = TestUtils.obterPrimeiroResgateEncontrado();
        System.assertEquals(0, resgate.Resgates_de_credito__c);
    }
}