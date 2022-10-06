@isTest
public class AtualizarAtivosEmRenovacaoUseCaseTest {
    public static final String FORMA_DE_PAGAMENTO = 'Cartão de Crédito';
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void makeData(){

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.SBQQ_Subscription_Trigger__c = true;
        checkBoxTrigger.Contrato_Flow__c  = false;
        insert checkBoxTrigger;

        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity oportunidade = TestUtils.criarOportunidade(conta, FORMA_DE_PAGAMENTO, false);
        insert oportunidade;

        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(oportunidade, FORMA_DE_PAGAMENTO, true);
        Product2 produto = TestUtils.criarProdutoCompletoDuplo();
        insert produto;
        Product2 produtoProrrogacao = TestUtils.criarProdutoTaxaDeProrrogacao();
        insert produtoProrrogacao;
        PricebookEntry pbe = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 361.68);
        insert pbe;
        SBQQ__QuoteLine__c quoteLine = TestUtils.criarLinhaDeCotacao(cotacao, produto, pbe, DIARIAS);
        insert quoteLine;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);

        Date hoje = Date.today();

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produto, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLine.Id;
        assinaturaAtual.SBQQ__SubscriptionStartDate__c = hoje.addMonths(-23);
        assinaturaAtual.SBQQ__SubscriptionEndDate__c = assinaturaAtual.SBQQ__SubscriptionStartDate__c.addMonths(12);
        assinaturaAtual.SBQQ__RenewedDate__c = hoje;
        insert assinaturaAtual;
    }

    @isTest
    static void atribuirMaisUmAnoAsDariasDisponiveisDeAssinaturasRenovadasTest() {
        
        SBQQ__Subscription__c assinaturaAtual = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Map<Id, SBQQ__Subscription__c> mapaTeste = new Map<Id, SBQQ__Subscription__c>();

        SBQQ__Subscription__c antigaAssinatura = new SBQQ__Subscription__c();
        Date hoje = Date.today();
        antigaAssinatura.Id = assinaturaAtual.Id;

        mapaTeste.put(antigaAssinatura.Id, antigaAssinatura);

        List<Asset> mudanca = [Select Id, Status From Asset Where Name = 'Diária - Completo Duplo'];
        For(Asset item : mudanca){
            item.Status = 'Disponível';
        }
        update mudanca;
        
        Asset assetAntesRenovacao = [Select Id, Name,Data_Validade_Inicio__c,Data_Validade_Fim__c, SBQQ__SubscriptionEndDate__c From Asset Where SBQQ__CurrentSubscription__c =: assinaturaAtual.Id limit 1];
		AtualizarAtivosEmRenovacaoUseCase classeTeste = new AtualizarAtivosEmRenovacaoUseCase(mapaTeste, new List<SBQQ__Subscription__c>{assinaturaAtual});

        test.startTest();
		classeTeste.executar();
        test.stopTest();

        SBQQ__Subscription__c assinaturaResposta = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Asset assetDepoisRenovacao = [Select Id, Name,Data_Validade_Inicio__c,Data_Validade_Fim__c, SBQQ__SubscriptionEndDate__c From Asset Where SBQQ__CurrentSubscription__c =: assinaturaAtual.Id limit 1];
		System.debug('assetAntesRenovacao: ' + assetAntesRenovacao);
        System.debug('assetDepoisRenovacao: ' + assetDepoisRenovacao);
        System.debug('assinaturaResposta: ' + assinaturaResposta);
        System.assertEquals(assetAntesRenovacao.Data_Validade_Fim__c.addYears(1), assetDepoisRenovacao.Data_Validade_Fim__c);
    }
    
}