@isTest
public without sharing class InscricaoSubflowCriarAtivosTest {
    @isTest 
    static void diariasDisponiveisDaAssinaturaRenovadaDevemTerOVinculoDaAssinaturaDeRenovacaoTest(){
        
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Assinatura_Flow__c = true;
        checkBoxTrigger.Contrato_Flow__c = false;
        insert checkBoxTrigger;

        Account acc = TestUtils.criarConta(true);
        Contact c = TestUtils.criarContato(acc, true);
        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(acc, true);

        Product2 produtoBasicoDuplo = TestUtils.criarProdutoBasicoDuplo();
        insert produtoBasicoDuplo;
        insert TestUtils.criarProdutoMulta();
        insert TestUtils.criarProdutoTaxaAdministrativo();

        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoBasicoDuplo, 150);
        insert pbe;
        Test.startTest();
        SBQQ__Subscription__c assinaturaAdesao = criarCenarioDeAdesao(acc, produtoBasicoDuplo, contratoPai, pbe);
        SBQQ__Subscription__c assinaturaDeRenovacao = criarCenarioDeRenovacao(assinaturaAdesao, acc, produtoBasicoDuplo, contratoPai, pbe);
        Test.stopTest();
 		List<Asset> diariasDisponiveiss = [SELECT Id, Status, Assinatura_Renovada__c, SBQQ__CurrentSubscription__c From Asset];
        System.debug('diariasDisponiveiss:'+ JSON.serialize(diariasDisponiveiss));
        
        System.debug('Assinatura Adesao: ' + assinaturaAdesao.Id);
        System.debug('Assinatura Renovada: ' + assinaturaDeRenovacao.Id);

        List<Asset> diariasDisponiveis = [SELECT Id, Status, Assinatura_Renovada__c, SBQQ__CurrentSubscription__c From Asset WHERE Status = 'Disponível' AND SBQQ__CurrentSubscription__c =:assinaturaAdesao.Id];

        for(Asset diaria : diariasDisponiveis) {
            system.assertEquals(diaria.Assinatura_Renovada__c, assinaturaDeRenovacao.Id);
        }

    }
    
    public static SBQQ__Subscription__c criarCenarioDeRenovacao(SBQQ__Subscription__c assinaturaAdesao, Account acc, Product2 produto, Contrato_Pai__c contratoPai, PricebookEntry pbe){
        SBQQ__Quote__c cotacaoRenovada = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.DEBITO_CONTA, false);
        cotacaoRenovada.SBQQ__PricebookId__c = Test.getStandardPricebookId();
        cotacaoRenovada.SBQQ__Type__c = SubscriptionPickListsValues.RENEWABLE;
        insert cotacaoRenovada;
        
        SBQQ__QuoteLine__c linhaCotacaoRenovada = TestUtils.criarLinhaDeCotacao(cotacaoRenovada, produto, pbe, 4);
        linhaCotacaoRenovada.SBQQ__RenewedSubscription__c = assinaturaAdesao.Id;
        insert linhaCotacaoRenovada;
        
        Contract contratoFilhoRenovado = TestUtils.criarContratoFilho(true, acc, contratoPai, Test.getStandardPricebookId());
        SBQQ__Subscription__c assinaturaRenovada = TestUtils.criarAssinatura(false, acc, produto, contratoFilhoRenovado);
        assinaturaRenovada.SBQQ__QuoteLine__c = linhaCotacaoRenovada.id;
        insert assinaturaRenovada;
        return assinaturaRenovada;
    }

    public static SBQQ__Subscription__c criarCenarioDeAdesao(Account acc, Product2 produto, Contrato_Pai__c contratoPai, PricebookEntry pbe){                
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.DEBITO_CONTA, false);
        cotacao.SBQQ__PricebookId__c = Test.getStandardPricebookId();
        insert cotacao;       
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, 4);
        insert linhaCotacao;
                
        Contract contratoFilho = TestUtils.criarContratoFilho(true, acc, contratoPai, Test.getStandardPricebookId());
        
        SBQQ__Subscription__c assinaturaAdesao = TestUtils.criarAssinatura(false, acc, produto, contratoFilho);        
        assinaturaAdesao.SBQQ__QuoteLine__c = linhaCotacao.id;
        insert assinaturaAdesao;
                        
        List<Asset> assets = new List<Asset>{
            	new Asset(AccountId = acc.id, Name = 'Credito1', Status = AssetPickListsValues.INDISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),  
          		new Asset(AccountId = acc.id, Name = 'Credito2', Status = AssetPickListsValues.INDISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),
           		new Asset(AccountId = acc.id, Name = 'Credito3', Status = AssetPickListsValues.INDISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),
                new Asset(AccountId = acc.id, Name = 'Credito4', Status = AssetPickListsValues.INDISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),
                new Asset(AccountId = acc.id, Name = 'Credito5', Status = AssetPickListsValues.INDISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),
                new Asset(AccountId = acc.id, Name = 'Credito6', Status = AssetPickListsValues.INDISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),
                new Asset(AccountId = acc.id, Name = 'Credito7', Status = AssetPickListsValues.INDISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),
                new Asset(AccountId = acc.id, Name = 'Credito8', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),
                new Asset(AccountId = acc.id, Name = 'Credito9', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id),
                new Asset(AccountId = acc.id, Name = 'Credito10', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = assinaturaAdesao.id)
        };
        insert assets;
        return assinaturaAdesao;
    }
}