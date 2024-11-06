@isTest
public class AnteciparRenovacaoAssinaturaUseCaseTest {

    @TestSetup
    public static void criarDados() {

        FaturaVindiCalloutBuilderTest.setupMockInitializer();

        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.Contrato_Trigger__c = true;
        checkBoxTrigger.SBQQ_Quote_Trigger__c = true;
        checkBoxTrigger.Contrato_Flow__c = false;
        checkBoxTrigger.Oportunidade_Trigger__c = true;
        insert checkBoxTrigger;

        Account conta = TestUtils.criarConta(false);
        conta.Limite_de_Credito__c = 500000;
        conta.Data_Ulitma_Analise_Credito__c = Date.today();
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Opportunity opp = TestUtils.criarOportunidade(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);
        opp.StageName = OpportunityPickListsValues.FECHADOGANHO;
        update opp;
        
        SBQQ__Quote__c quote = TestUtils.criarCotacao(opp, OpportunityPickListsValues.CARTAO_CREDITO, true);

        Product2 basico = TestUtils.criarProdutoBasicoDuplo();
        basico.Valor_Maximo__c = 161.37;
        basico.IdVindi__c = '172758';
        insert basico;

        Pricebook2 catalogoRenovacao = new Pricebook2();
        catalogoRenovacao.Name = 'Renovação';
        catalogoRenovacao.IsActive = true;
        insert catalogoRenovacao;

        PricebookEntry entradaPadrao = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), basico, 300.90);
        PricebookEntry entradaRenovacao = TestUtils.criarPricebookEntry(catalogoRenovacao.Id, basico, 310.90);
        insert new List<PricebookEntry>{entradaPadrao, entradaRenovacao};

        SBQQ__QuoteLine__c linhaBasico = TestUtils.criarLinhaDeCotacao(quote, basico, entradaRenovacao, 7);
        linhaBasico.IdVindiItemAssinatura__c = '799523';
        insert linhaBasico;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, catalogoRenovacao.Id, quote.Id, opp.Id);
        contratoFilho.StartDate = Date.today().addMonths(-10);
        insert contratoFilho;

        SBQQ__Subscription__c assBasico = TestUtils.criarAssinatura(false, conta, basico, contratoFilho, linhaBasico);
        assBasico.DiariasNaoUtilizadas__c = 7;
        insert assBasico;

        List<Asset> ativos = new List<Asset>();
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        ativos.add(TestUtils.criarAtivo(false, conta, basico, assBasico));
        insert ativos;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);

        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);
    }

    @isTest
    public static void sucessoNaAntecipacaoDeveCriarEAtualizarRegistrosCorretamenteTest() {
        SBQQ__Subscription__c assinaturaAdesao = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        PricebookEntry entradaRenovacao = [SELECT Id FROM PricebookEntry WHERE UnitPrice = 310.90 LIMIT 1];

        Test.startTest();
        AnteciparRenovacaoAssinaturaUseCase.Saida saida =  new AnteciparRenovacaoAssinaturaUseCase(assinaturaAdesao, caso, entradaRenovacao.Id, true).executar();
        Test.stopTest();

        assinaturaAdesao = obterAssinaturaDeAdesao(assinaturaAdesao.Id);
        caso = obterCaso();
        List<Opportunity> oportunidadesDeRenovacao = obterOportunidadeDaAntecipacaoRenovacao();
        Opportunity oportunidadeDeRenovacao = oportunidadesDeRenovacao.get(0);
        SBQQ__Quote__c cotacaoDeRenovacao = obterCotacaoDaAntecipacaoRenovacao(oportunidadeDeRenovacao.Id);

        SBQQ__QuoteLine__c linhaDeRenovacao = obterLinhaDeCotacaoDaAntecipacaoRenovacao(cotacaoDeRenovacao.Id);

        Assert.isTrue(saida.limiteCreditoSuficiente, 'Deveria ter limite de crédito suficiente');
        Assert.isNotNull(saida.oportunidadeId, 'O id da oportunidade não deveria ser nulo');

        // System.assertEquals(SubscriptionPickListsValues.ONETIME, assinaturaAdesao.SBQQ__SubscriptionType__c, 'O tipo deveria ser One-time');
        // System.assertEquals(SubscriptionPickListsValues.ONETIME, assinaturaAdesao.SBQQ__ProductSubscriptionType__c, 'O tipo deveria ser One-time');
        // System.assertEquals(Date.today(), assinaturaAdesao.SBQQ__RenewedDate__c, 'A data de renovação deveria ser hoje');

        System.assertEquals(CasePickListsValues.FINALIZADO, caso.Status, 'O status do caso deveria ser finalizado');
        System.assertEquals(assinaturaAdesao.Id, caso.Assinatura__c, 'Deveria ter vinculado a assinatura ao caso');

        System.assertEquals('(Antecipação de renovação) Test Account', oportunidadeDeRenovacao.Name, 'O nome da opp deveria ser esse');
        System.assertEquals(OpportunityPickListsValues.FECHADOGANHO, oportunidadeDeRenovacao.StageName, 'A fase da opp deveria ser Fechado Ganho');

        System.assert(cotacaoDeRenovacao != null, 'Deveria ter criado a cotação');
        System.assertEquals(QuotePickListsValues.APROVADA, cotacaoDeRenovacao.SBQQ__Status__c, 'O status da cotação deveria ser aprovado');

        System.assert(linhaDeRenovacao != null, 'Deveria ter criado a linha de cotação');
    }

    @isTest
    public static void contaSemLimiteDeCreditoSuficienteDeveGerarOppEmAnaliseDeCreditoTest() {
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Limite_de_Credito__c = 1;
        update conta;

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();


        SBQQ__Subscription__c assinaturaAdesao = TestUtils.obterPrimeiraAssinaturaEncontrada();
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();

        PricebookEntry entradaRenovacao = [SELECT Id FROM PricebookEntry WHERE UnitPrice = 310.90 LIMIT 1];

        Test.startTest();
        AnteciparRenovacaoAssinaturaUseCase.Saida saida =  new AnteciparRenovacaoAssinaturaUseCase(assinaturaAdesao, caso, entradaRenovacao.Id, false).executar();
        Test.stopTest();

        assinaturaAdesao = obterAssinaturaDeAdesao(assinaturaAdesao.Id);
        caso = obterCaso();
        List<Opportunity> oportunidadesDeRenovacao = obterOportunidadeDaAntecipacaoRenovacao();
        Opportunity oportunidadeDeRenovacao = oportunidadesDeRenovacao.get(0);
        SBQQ__Quote__c cotacaoDeRenovacao = obterCotacaoDaAntecipacaoRenovacao(oportunidadeDeRenovacao.Id);

        SBQQ__QuoteLine__c linhaDeRenovacao = obterLinhaDeCotacaoDaAntecipacaoRenovacao(cotacaoDeRenovacao.Id);

        Assert.isFalse(saida.limiteCreditoSuficiente, 'Não deveria ter limite de crédito suficiente');
        Assert.isNotNull(saida.oportunidadeId, 'O id da oportunidade não deveria ser nulo');

        System.assertEquals(CasePickListsValues.FINALIZADO, caso.Status, 'O status do caso deveria ser finalizado');
        System.assertEquals(assinaturaAdesao.Id, caso.Assinatura__c, 'Deveria ter vinculado a assinatura ao caso');

        System.assertEquals('(Antecipação de renovação) Test Account', oportunidadeDeRenovacao.Name, 'O nome da opp deveria ser esse');
        System.assertEquals(OpportunityPickListsValues.ANALISE_CREDITO, oportunidadeDeRenovacao.StageName, 'A fase da opp deveria ser Análise de Crédito');

        System.assert(cotacaoDeRenovacao != null, 'Deveria ter criado a cotação');
        System.assertEquals(QuotePickListsValues.APROVADA, cotacaoDeRenovacao.SBQQ__Status__c, 'O status da cotação deveria ser aprovado');

        System.assert(linhaDeRenovacao != null, 'Deveria ter criado a linha de cotação');
    }

    @isTest
    public static void cenarioDeExcecaoDeveReverterAlteracoesTest() {
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        PricebookEntry entradaRenovacao = [SELECT Id FROM PricebookEntry WHERE UnitPrice = 310.90 LIMIT 1];

        Exception excecao;
        Test.startTest();
        try {
            new AnteciparRenovacaoAssinaturaUseCase(null, caso, entradaRenovacao.Id, true).executar();
        } catch (Exception ex) {
            excecao = ex;
        }
        Test.stopTest();

        List<Opportunity> oportunidadesDeRenovacao = obterOportunidadeDaAntecipacaoRenovacao();

        System.assert(oportunidadesDeRenovacao.isEmpty(), 'Não deveria ter criado a opp');
        System.assert(excecao != null, 'Deveria ter gerado uma exceção');
    }


    // métodos auxiliares

    private static List<Opportunity> obterOportunidadeDaAntecipacaoRenovacao() {
        return [SELECT Id,
                        Name,
                        StageName,
                        Tipo_da_Oportunidade__c,
                        Amount
                    FROM Opportunity 
                    WHERE Tipo_da_Oportunidade__c =: OpportunityPickListsValues.ANTECIPACAO_RENOVACAO 
                    LIMIT 1];
    }

    private static SBQQ__Subscription__c obterAssinaturaDeAdesao(Id id) {
        return [SELECT Id,
                        Name,
                        SBQQ__StartDate__c,
                        SBQQ__RenewedDate__c,
                        SBQQ__SubscriptionType__c,
                        SBQQ__ProductSubscriptionType__c
                    FROM SBQQ__Subscription__c 
                    WHERE Id =: id];
    }

    private static SBQQ__Quote__c obterCotacaoDaAntecipacaoRenovacao(Id oportunidadeId) {
        return [SELECT Id,
                        SBQQ__Opportunity2__c,
                        SBQQ__Status__c,
                        SBQQ__NetAmount__c
                    FROM SBQQ__Quote__c 
                    WHERE SBQQ__Opportunity2__c =: oportunidadeId];
    }

    private static SBQQ__QuoteLine__c obterLinhaDeCotacaoDaAntecipacaoRenovacao(Id cotacaoId) {
        return [SELECT Id,
                        SBQQ__Quote__c
                    FROM SBQQ__QuoteLine__c 
                    WHERE SBQQ__Quote__c =: cotacaoId];
    }

    private static Case obterCaso() {
        return [SELECT Id, Status, Assinatura__c FROM Case LIMIT 1];
    }
}