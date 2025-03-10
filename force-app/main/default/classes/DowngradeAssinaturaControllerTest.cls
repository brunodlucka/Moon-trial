@isTest
public class DowngradeAssinaturaControllerTest {
    
    @TestSetup
    static void makeData() {
        Account conta = TestUtils.criarConta(false);
        conta.Id_Assinatura_Vindi__c = '585009';
        insert conta;

        Contact contato = TestUtils.criarContato(conta, true);

        Contrato_Pai__c contratoPai = TestUtils.criarContratoPai(conta, true);

        Id bookPadraoId = Test.getStandardPricebookId();

        Contract contratoFilho = TestUtils.criarContratoFilho(false, conta, contratoPai, bookPadraoId);
        contratoFilho.Id_Assinatura_SAP__c =  '999999';
        insert contratoFilho;

        Product2 produtoBasicoDuplo = TestUtils.criarProdutoBasicoDuplo();
        produtoBasicoDuplo.IdVindi__c = '160010';
        insert produtoBasicoDuplo;

        Product2 produtoCompletoDuplo = TestUtils.criarProdutoCompletoDuplo();
        produtoCompletoDuplo.IdVindi__c = '172758';
        insert produtoCompletoDuplo;

        Product2 produtoMulta = TestUtils.criarProdutoMulta();
        insert produtoMulta;

        Product2 produtoTaxaAdministrativo = TestUtils.criarProdutoTaxaAdministrativo();
        insert produtoTaxaAdministrativo;

        PricebookEntry pricebookEntryBasicoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoBasicoDuplo, 200);
        insert pricebookEntryBasicoDuplo;
        
        PricebookEntry pricebookEntryCompletoDuplo = TestUtils.criarPricebookEntry(bookPadraoId, produtoCompletoDuplo, 300);
        insert pricebookEntryCompletoDuplo;
        
        PricebookEntry pricebookEntryMulta = TestUtils.criarPricebookEntry(bookPadraoId, produtoMulta, 215);
        insert pricebookEntryMulta;

        SBQQ__Quote__c cotacaoAtual = TestUtils.criarCotacaoSemOpp(conta, OpportunityPickListsValues.CARTAO_CREDITO, true);

        SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = TestUtils.criarLinhaDeCotacao(cotacaoAtual, produtoCompletoDuplo, pricebookEntryCompletoDuplo, 7);
        linhaCotacaoProdutoAtual.IdVindiItemAssinatura__c = '813381';
        linhaCotacaoProdutoAtual.SBQQ__DefaultSubscriptionTerm__c = 12;
        insert linhaCotacaoProdutoAtual;

        SBQQ__Subscription__c assinaturaAtual = TestUtils.criarAssinatura(false, conta, produtoCompletoDuplo, contratoFilho);
        assinaturaAtual.SBQQ__QuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__OriginalQuoteLine__c = linhaCotacaoProdutoAtual.Id;
        assinaturaAtual.SBQQ__Quantity__c = 8;
        assinaturaAtual.DiariasNaoUtilizadas__c = 8;
        insert assinaturaAtual;

        Entitlement direito = TestUtils.criarDireito(true, conta);
        Administracao_de_Assuntos__c admAssunto = TestUtils.criarAssunto(true, direito);
        Protocolo__c protocol = new Protocolo__c();
        protocol.Conta__c = conta.Id;
        insert protocol;

        Case caso = new Case();
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Status = 'Novo';
        caso.Assunto__c = admAssunto.Id;
        caso.Categoria__c = 'Automático';
        caso.Origin = 'Email';
        caso.Tipo_de_atendimento__c = 'Ativo';
        caso.Protocolo__c = protocol.Id;
        insert caso;
    }

    @isTest
    public static void deveChamarAControllerDeDowngradeComSucessoTest() {
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        PricebookEntry pbEntryNovoPlano = [SELECT Id, UnitPrice, Pricebook2Id, Product2Id FROM PricebookEntry WHERE ProductCode = 'BASICODUPLO'];

        DowngradeAssinaturaController.FlowInput input = new DowngradeAssinaturaController.FlowInput();
        input.assinaturaAtual = assinatura;
        input.assinaturaEscolhida = 'Assinatura Atual';
        input.credito = 1;
        input.diariasRestantesContratadasDoPlanoAtual = 1;
        input.diariasRestantesNaoUtilizadasDoPlanoAtual = 1;
        input.diferencaValorLiquido = 1;
        input.idDoCaso = caso.Id;
        input.multaNaoCompensatoria = 1;
        input.multaPermanenciaMinima = 1;
        input.priceBookEntryNovoPlano = pbEntryNovoPlano;
        input.quantidadeDiariasDowngrade = 1;
        input.saldoDevedor = 1;
        input.totalCiclosNovoPlano = 1;
        input.valorLiquidoUnitarioPlanoAtualAlterado = 1;
        input.valorLiquidoUnitarioPlanoDowngrade = 1;
        input.cicloAtual = 2;
        input.totalCiclos = 12;

        Test.startTest();
        List<DowngradeAssinaturaController.FlowOutput> flowOutputs = DowngradeAssinaturaController.downgradeFlow(new List<DowngradeAssinaturaController.FlowInput> { input });
        Test.stopTest();

        Assert.isFalse(flowOutputs.isEmpty());
        Assert.isTrue(flowOutputs[0].retorno);
    }

    @isTest
    public static void deveChamarAControllerDeDowngradeComFalhaTest() {
        DowngradeAssinaturaController.FlowInput input = new DowngradeAssinaturaController.FlowInput();

        Test.startTest();
        List<DowngradeAssinaturaController.FlowOutput> flowOutputs = DowngradeAssinaturaController.downgradeFlow(new List<DowngradeAssinaturaController.FlowInput> { input });
        Test.stopTest();

        Assert.isFalse(flowOutputs.isEmpty());
        Assert.isFalse(flowOutputs[0].retorno);
    }
}