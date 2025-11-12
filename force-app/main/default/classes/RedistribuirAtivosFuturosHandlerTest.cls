@isTest
public class RedistribuirAtivosFuturosHandlerTest {
    @TestSetup
    static void makeData(){
        Account conta = TestUtils.criarConta(true);
        Contact contato = TestUtils.criarContato(conta, true);

        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        produto.Valor_Maximo__c = 9999;
        produto.Valor_Minimo__c = 0;
        insert produto;

        Pricebook2 pricebook = TestUtils.criarPriceBookVazio();
        insert pricebook;

        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(), IsActive = true);
        update standardPricebook;

        PricebookEntry pricebookEntry = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produto, 200);
        insert pricebookEntry;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(true, conta, contratoPai, pricebook.Id);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.DEBITO_CONTA, true);

        Opportunity oportunidade = TestUtils.obterPrimeiraOportunidadeEncontrada();
        SBQQ__Quote__c quoteFutura = TestUtils.criarCotacao(oportunidade, OpportunityPickListsValues.DEBITO_CONTA, false);
        quoteFutura.SBQQ__Status__c = QuotePickListsValues.DRAFT;
        quoteFutura.CotacaoFutura__c = true;
        quoteFutura.SBQQ__Type__c = QuotePickListsValues.ADICAO_DE_DIARIAS;
        insert quoteFutura;

        oportunidade.Bypass_Validacao__c = true;
        oportunidade.StageName = OpportunityPickListsValues.FECHADOGANHO;
        oportunidade.Parecer_do_Analista__c = OpportunityPickListsValues.APROVADO;
        update oportunidade;

        SBQQ__Quote__c quote = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linha = TestUtils.criarLinhaDeCotacao(quote, produto, pricebookEntry, 7);
        insert linha;

        SBQQ__Subscription__c assinatura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linha);
        assinatura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
        assinatura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.RENEWABLE;
        assinatura.SBQQ__RenewalQuantity__c = 7;
        insert assinatura;

        quoteFutura.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        update quoteFutura;

        SBQQ__Subscription__c assinaturaFutura = TestUtils.criarAssinatura(false, conta, produto, contratoFilho, linha);
        assinaturaFutura.SBQQ__ProductSubscriptionType__c = SubscriptionPickListsValues.ONETIME;
        assinaturaFutura.SBQQ__SubscriptionType__c = SubscriptionPickListsValues.ONETIME;
        assinaturaFutura.SBQQ__RenewalQuantity__c = 7;
        assinaturaFutura.Status__c = SubscriptionPickListsValues.FUTURA;
        assinaturaFutura.AssinaturaVigente__c = assinatura.Id;
        insert assinaturaFutura;

        assinatura.AssinaturaFutura__c = assinaturaFutura.Id;
        update assinatura;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
        Resgate__c resgate = TestUtils.criarResgate(true, conta, caso);

        List<Asset> ativos = new List<Asset>();
        List<Asset> ativosFuturos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, produto, assinatura));
        ativos.add(TestUtils.criarAtivo(false, conta, produto, assinatura));
        ativos.add(TestUtils.criarAtivo(false, conta, produto, assinatura));
        ativosFuturos.add(TestUtils.criarAtivo(false, conta, produto, assinaturaFutura));
        ativosFuturos.add(TestUtils.criarAtivo(false, conta, produto, assinaturaFutura));
        ativosFuturos.add(TestUtils.criarAtivo(false, conta, produto, assinaturaFutura));

        for (Asset ativo : ativos) {
            ativo.SBQQ__CurrentSubscription__c = assinatura.Id;
        }

        for (Asset ativo : ativosFuturos) {
            ativo.AtivoFuturo__c = true;
            ativo.Resgate__c = resgate.Id;
            ativo.SBQQ__CurrentSubscription__c = assinaturaFutura.Id;
        }
        ativos.addAll(ativosFuturos);
        insert ativos;
    }

    @isTest
    public static void redistribuirAtivosFuturosTest(){

        SBQQ__Subscription__c sub = [SELECT Id FROM SBQQ__Subscription__c WHERE Status__c = :SubscriptionPickListsValues.FUTURA LIMIT 1];
        SBQQ__Subscription__c subFutura = [SELECT Id, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c FROM SBQQ__Subscription__c WHERE Status__c != :SubscriptionPickListsValues.FUTURA LIMIT 1];

        RedistribuirAtivosFuturos__e ativosEvento = new RedistribuirAtivosFuturos__e();
        ativosEvento.AssinaturaAtualId__c = sub.Id;
        ativosEvento.AssinaturaFuturaId__c = subFutura.Id;
        ativosEvento.NovaDataInicio__c = System.today();
        ativosEvento.NovaDataFim__c = System.today().addYears(1);

        Test.startTest();

            Database.SaveResult saveResult = EventBus.publish(ativosEvento);

        Test.stopTest();

        System.debug('Erros: ' + saveResult.getErrors());
        Assert.isTrue(saveResult.isSuccess());
    }
}