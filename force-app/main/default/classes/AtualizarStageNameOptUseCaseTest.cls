/**
 * @Author: Bruno Pereira
 * @Descrição: TESTE da Classe USE CASE para chamar integração e adicionar
 *             Produtos em uma Assinatura já Existente.
 * @Data: 23/12/2021
 */
@isTest
public class AtualizarStageNameOptUseCaseTest {
    public static final String FORMA_DE_PAGAMENTO = 'Débito em Conta';
    public static final Decimal PRECO = 30.0;
    public static final Integer DIARIAS = 7;

    @TestSetup
    static void criarDados() {
        Account conta = TestUtils.criarConta(false);
        conta.Data_Ulitma_Analise_Credito__c = System.Today();
        conta.Limite_de_Credito__c = 15000;
        conta.Type = AccountPickListsValues.CLIENTE;
        insert conta;
        
        TriggerFlow__c checkBoxTrigger = new TriggerFlow__c();
        checkBoxTrigger.SBQQ_Quote_Trigger__c = true;
        insert checkBoxTrigger;

        Contact contato = TestUtils.criarContato(conta, true);
        Opportunity opt = TestUtils.criarOportunidade(conta, contato, FORMA_DE_PAGAMENTO, true);
        SBQQ__Quote__c cotacao = TestUtils.criarCotacao(opt, FORMA_DE_PAGAMENTO, false);
        cotacao.SBQQ__Type__c = QuotePickListsValues.ADICAO_DIARIAS;
        cotacao.SBQQ__Account__c = conta.Id;
        insert cotacao;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c assunto = TestUtils.criarAssunto(true, direito);
        Case caso = TestUtils.criarCaso(true, conta, contato, assunto);

        opt.SBQQ__PrimaryQuote__c = cotacao.Id;
        opt.Type = AccountPickListsValues.PROSPECT;
        opt.Bypass_Validacao__c = true;
        opt.StageName = OpportunityPickListsValues.NEGOCIACAO;
        opt.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ADESAO_DIARIAS;
        opt.Origem_da_Oportunidade__c = OpportunityPickListsValues.COMUNIDADE;
        opt.Caso_de_Upgrade__c = caso.Id;
        update opt;

        Product2 produtoAtual = TestUtils.criarProdutoBasicoDuplo();
        produtoAtual.IdVindi__c = '172758';
        insert produtoAtual;

        PricebookEntry pbeAntigo = TestUtils.criarPricebookEntry(Test.getStandardPricebookId(), produtoAtual, 361.68);
        insert pbeAntigo;

        SBQQ__QuoteLine__c quoteLineAntigo = TestUtils.criarLinhaDeCotacao(cotacao, produtoAtual, pbeAntigo, 7);
        quoteLineAntigo.IdVindiItemAssinatura__c = '799523';
        insert quoteLineAntigo;

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);
        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, Test.getStandardPricebookId());
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoAtual, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = quoteLineAntigo.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = quoteLineAntigo.Id;
        assinaturaAtual.DiariasUtilizadas__c = 0;
        insert assinaturaAtual;

        opt.Assinatura_para_Upgrade__c = assinaturaAtual.Id;
        update opt;

        Request_Parameters__c request = new Request_Parameters__c ();
        request.Name = 'AdicionarProdutoNaAssinaturaVindi';
        request.Endpoint__c = '/product_items';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'POST';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';
        insert request;
        
        Id catalogoId = Test.getStandardPricebookId();
        Product2 produto = TestUtils.criarProdutoBasicoDuplo();
        insert produto;

        PricebookEntry pb = TestUtils.criarPricebookEntry(catalogoId, produto, PRECO);
        insert pb;

        SBQQ__QuoteLine__c linhaCotacao = TestUtils.criarLinhaDeCotacao(cotacao, produto, pb , DIARIAS);
        insert linhaCotacao;
    }

    @isTest
    static void flowAdicionarDiariasDentroDoLimiteDeCredito_DeveEnviarOportunidadeParaFechadoGanhoTest() {
        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();
        quote.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        Test.startTest();
        update quote;
        Test.stopTest();

        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        Opportunity op = TestUtils.obterPrimeiraOportunidadeEncontrada();
        System.assert(op.StageName == OpportunityPickListsValues.FECHADOGANHO);
    }

    @isTest
    static void flowAdicionarDiariasForaDoLimiteDeCredito_DeveEnviarOportunidadeParaAnaliseDeCreditoTest() {        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();
        conta.Limite_de_Credito__c = 100;
        update conta;

        SBQQ__Quote__c quote = TestUtils.obterPrimeiraCotacaoEncontrada();

        quote.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        Test.startTest();
        update quote;
        Test.stopTest();

        SBQQ__QuoteLine__c quoteLine = TestUtils.obterPrimeiraQuoteLineEncontrada();
        Opportunity opp = TestUtils.obterPrimeiraOportunidadeEncontrada();
        System.assertEquals(OpportunityPickListsValues.ANALISE_CREDITO, opp.StageName);
    }

    @isTest
    static void flowUpgradeDePlanosDentroDoLimiteDeCredito_DeveEnviarOportunidadeParaFechadoGanhoTest(){
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{TestUtils.obterPrimeiraCotacaoEncontrada()};
        cotacoes[0].SBQQ__Status__c = QuotePickListsValues.APROVADA;
        update cotacoes[0];

        Opportunity oportunidadeTeste = TestUtils.obterPrimeiraOportunidadeEncontrada();
        oportunidadeTeste.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;
        update oportunidadeTeste;

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);

        Test.startTest();
        handler.executar();
        Test.stopTest();

        Opportunity oportunidadeTesteResultado = TestUtils.obterPrimeiraOportunidadeEncontrada();

        System.assertEquals(OpportunityPickListsValues.FECHADOGANHO, oportunidadeTesteResultado.StageName);
    }

    @isTest
    static void flowUpgradeDePlanosForaDoLimiteDeCredito_DeveEnviarOportunidadeParaAnaliseDeCreditoTest(){
        Account contaTeste = TestUtils.obterPrimeiraContaEncontrada();
        contaTeste.Limite_de_Credito__c = 50;
        update contaTeste;
        Opportunity oportunidadeTeste = TestUtils.obterPrimeiraOportunidadeEncontrada();
        oportunidadeTeste.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;
        update oportunidadeTeste;
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{TestUtils.obterPrimeiraCotacaoEncontrada()};
        cotacoes[0].SBQQ__Status__c = QuotePickListsValues.APROVADA;
        update cotacoes[0];

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);

        Test.startTest();
        handler.executar();
        Test.stopTest();

        Opportunity oportunidadeTesteResultado = TestUtils.obterPrimeiraOportunidadeEncontrada();

        System.assertEquals(OpportunityPickListsValues.ANALISE_CREDITO, oportunidadeTesteResultado.StageName);
    }

    @isTest
    static void getIdsOportunidadesTest() {
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{TestUtils.obterPrimeiraCotacaoEncontrada()};
        Opportunity oportunidadeTeste = TestUtils.obterPrimeiraOportunidadeEncontrada();

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);

        List<String> idsRetorno = new List<String>();

        Test.startTest();
        idsRetorno = handler.getIdsOportunidades(cotacoes);
        Test.stopTest();

        System.assertEquals(oportunidadeTeste.Id, idsRetorno[0]);

    }

    @isTest
    static void getIdsContasTest() {
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{TestUtils.obterPrimeiraCotacaoEncontrada()};
        Account contaTeste = TestUtils.obterPrimeiraContaEncontrada();

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);

        List<String> idsRetorno = new List<String>();

        Test.startTest();
        idsRetorno = handler.getIdsContas(cotacoes);
        Test.stopTest();

        System.assertEquals(contaTeste.Id, idsRetorno[0]);
    }

    @isTest
    static void verificarSeTipoDaOportunidadeEIgualAdicaoDeDiariasTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;

        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao};
        Opportunity oportunidadeTeste = TestUtils.obterPrimeiraOportunidadeEncontrada();

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);

        Boolean booleanTest = handler.verificarSeTipoDaOportunidadeEIgualAdicaoDeDiarias(oportunidadeTeste, cotacoes[0]);

        System.assertEquals(true, booleanTest);
    }

    @isTest
    static void verificarSeTipoDaOportunidadeEIgualUpgradePlanoTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;

        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao};
        Opportunity oportunidadeTeste = TestUtils.obterPrimeiraOportunidadeEncontrada();
        oportunidadeTeste.Tipo_da_Oportunidade__c = OpportunityPickListsValues.UPGRADE_PLANO;

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);

        Boolean booleanTest;

        Test.startTest();
        booleanTest = handler.verificarSeTipoDaOportunidadeEIgualUpgradePlano(oportunidadeTeste, cotacoes[0]);
        Test.stopTest();

        System.assertEquals(true, booleanTest);
    }

    @isTest
    static void verificarSeTipoDaOportunidadeEIgualAntecipacaoDeRenovacaoTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;

        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao};
        Opportunity oportunidadeTeste = TestUtils.obterPrimeiraOportunidadeEncontrada();
        oportunidadeTeste.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);

        Boolean booleanTest;

        Test.startTest();
        booleanTest = handler.verificarSeTipoDaOportunidadeEIgualAntecipacaoDeRenovacao(oportunidadeTeste, cotacoes[0]);
        Test.stopTest();

        System.assertEquals(true, booleanTest);
    }

    @isTest
    static void cotacaoComValorDentroDoLimiteDoClienteTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao};
        Account contaTeste = TestUtils.obterPrimeiraContaEncontrada();
        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);
        Boolean booleanTest;
        Opportunity opt = new Opportunity();
        opt.Tipo_da_Oportunidade__c = OpportunityPickListsValues.ANTECIPACAO_RENOVACAO;
        opt.AdimplenteNaAntecipacaoRenovacao__c = true;

        Test.startTest();
        booleanTest = handler.cotacaoComValorDentroDoLimiteDoCliente(cotacoes[0], contaTeste, opt);
        Test.stopTest();

        System.assertEquals(true, booleanTest);
    }

    @isTest
    static void dataVigenteDaAnaliseDeCreditoTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao};
        Account contaTeste = TestUtils.obterPrimeiraContaEncontrada();
        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);
        Boolean booleanTest;

        Test.startTest();
        booleanTest = handler.dataVigenteDaAnaliseDeCredito(contaTeste);
        Test.stopTest();

        System.assertEquals(true, booleanTest);
    }

    @isTest
    static void cpqTerminouCalculosTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();

        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao};

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);

        Boolean booleanTest;

        Test.startTest();
        booleanTest = handler.cpqTerminouCalculos(cotacoes[0]);
        Test.stopTest();

        System.assertEquals(true, booleanTest);
    }

    @isTest
    static void ganharOportunidadeTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao};
        Account contaTeste = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity oportunidadeTeste = TestUtils.obterPrimeiraOportunidadeEncontrada();

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);
        Boolean booleanTest;

        Test.startTest();
        handler.ganharOportunidade(oportunidadeTeste, contaTeste, cotacoes[0], false);
        Test.stopTest();

        System.assertEquals(OpportunityPickListsValues.FECHADOGANHO, oportunidadeTeste.StageName);
    }

    @isTest
    static void passarParaAnaliseDeCreditoTest() {
        SBQQ__Quote__c cotacao = TestUtils.obterPrimeiraCotacaoEncontrada();
        List<SBQQ__Quote__c> cotacoes = new List<SBQQ__Quote__c>{cotacao};
        Account contaTeste = TestUtils.obterPrimeiraContaEncontrada();
        Opportunity oportunidadeTeste = TestUtils.obterPrimeiraOportunidadeEncontrada();

        AtualizarStageNameOportunidadeUseCase handler = new AtualizarStageNameOportunidadeUseCase(cotacoes);
        Boolean booleanTest;

        Test.startTest();
        handler.passarParaAnaliseDeCredito(oportunidadeTeste, contaTeste, cotacoes[0]);
        Test.stopTest();

        System.assertEquals(OpportunityPickListsValues.ANALISE_CREDITO, oportunidadeTeste.StageName);
    }
}