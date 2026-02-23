@isTest 
public class EfetuarReducaoAssinaturaUseCaseTest {
    @TestSetup 
    static void setup(){
        Account acc = TestUtils.criarConta(true);
        Contact c = TestUtils.criarContato(acc, true);
        Contrato_Pai__c pai = TestUtils.criarContratoPai(acc, true);
        Contract filho = TestUtils.criarContratoFilho(false, acc, pai, Test.getStandardPricebookId());
        filho.ID_Assinatura_SAP__c = '999999';
        filho.SBQQ__PreserveBundleStructureUponRenewals__c = false;//Alteramos o valor do campo SBQQ__PreserveBundleStructureUponRenewals__c para permitir realizar a atualização da Assinatura
        insert filho;
        Entitlement direito = TestUtils.criarDireito(true, acc);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, acc, c, assunto);
        
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;
        
        Product2 prod = TestUtils.criarProdutoBasicoDuplo();
        prod.IdVindi__c = '172758';
        insert prod;
        Product2 prodMulta = TestUtils.criarProdutoMulta();
        insert prodMulta;
        Product2 prodAdm = TestUtils.criarProdutoTaxaAdministrativo();
        insert prodAdm;
        SBQQ__Subscription__c sub = TestUtils.criarAssinatura(true, acc, prod, filho);
        
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), prod, 150);
        insert pbe;
        SBQQ__Quote__c cotacao = TestUtils.criarCotacaoSemOpp(acc, OpportunityPickListsValues.DEBITO_CONTA, false);
        cotacao.SBQQ__PricebookId__c = Test.getStandardPricebookId();
        insert cotacao;
        
        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, prod, pbe, 4);
        linhaCotacao.IdVindiItemAssinatura__c = '813381';
        linhaCotacao.IdVindiItemAssinaturaDesconto__c = '9006279';
        linhaCotacao.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linhaCotacao;
        
        sub.SBQQ__QuoteLine__c = linhaCotacao.id;
        sub.SBQQ__OriginalQuoteLine__c = linhaCotacao.Id;
        sub.DiariasNaoUtilizadas__c = 7;
        update sub;
        
        List<Asset> assets = new List<Asset>{
            	new Asset(AccountId = acc.id, Name = 'Credito1', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),  
          		new Asset(AccountId = acc.id, Name = 'Credito2', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
           		new Asset(AccountId = acc.id, Name = 'Credito3', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito4', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito5', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito6', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito7', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito8', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito9', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id),
                new Asset(AccountId = acc.id, Name = 'Credito10', Status = AssetPickListsValues.DISPONIVEL, Price = 1200, SBQQ__CurrentSubscription__c = sub.id)
        };
        
        insert assets;
    }

    @isTest 
    static void deveEfetuarReducaoDeDiariasComSucessoTest(){
        SBQQ__Subscription__c sub = TestUtils.obterPrimeiraAssinaturaEncontrada();

        Contract contrato = TestUtils.obterPrimeiroContratoEncontrado();
		Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        Test.startTest();
        List<EfetuarReducaoAssinaturaController.FlowInputs> reducaoInputsList = new List<EfetuarReducaoAssinaturaController.FlowInputs>();
        EfetuarReducaoAssinaturaController.FlowInputs reducaoInputs = new EfetuarReducaoAssinaturaController.FlowInputs();
        reducaoInputs.assinaturaId = sub.id;
        reducaoInputs.diasContratados = 7;
        reducaoInputs.diasAlterados = 4;
        reducaoInputs.totalCiclos = 12;
        reducaoInputs.cicloAtual = 2;
        reducaoInputs.multaNaoCompensatoria = 400;
        reducaoInputs.multaPermanenciaMinima = 0;
        reducaoInputs.credito = 500;
        reducaoInputs.novaMensalidade = 300;
        reducaoInputs.novoValorTotal = 3000;
        reducaoInputs.casoId = caso.Id;
        reducaoInputs.valorPago = 1000;
        reducaoInputs.ciclosPagos = 1;
        reducaoInputsList.add(reducaoInputs);

        EfetuarReducaoAssinaturaController.iniciar(reducaoInputsList);
        Test.stopTest();

        SBQQ__Subscription__c subAtualizada = TestUtils.obterPrimeiraAssinaturaEncontrada();
        SBQQ__QuoteLine__c novaLinha = [SELECT Id, IdVindiItemAssinaturaDesconto__c FROM SBQQ__QuoteLine__c WHERE Id = :subAtualizada.SBQQ__QuoteLine__c LIMIT 1];

        System.assert(sub.SBQQ__Quantity__c != subAtualizada.SBQQ__Quantity__c);
        Assert.areEqual('9006279', novaLinha.IdVindiItemAssinaturaDesconto__c, 'O desconto do cupom deve ser replicado para a nova linha de cotação');
    }	
}