@isTest
public class DowngradeAssinaturaUseCaseTest {
    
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
        linhaCotacaoProdutoAtual.IdVindiItemAssinaturaDesconto__c = '9006279';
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
    public static void deveRealizarDowngradeComSucessoTest() {
        Case caso = TestUtils.obterPrimeiroCasoEncontrado();
        SBQQ__Subscription__c assinatura = TestUtils.obterPrimeiraAssinaturaEncontrada();
        PricebookEntry pbEntryNovoPlano = [SELECT Id, UnitPrice, Pricebook2Id, Product2Id FROM PricebookEntry WHERE ProductCode = 'BASICODUPLO'];

        DowngradeAssinaturaUseCase.Parametros parametros = new DowngradeAssinaturaUseCase.Parametros();
        parametros.assinaturaAtual = assinatura;
        parametros.assinaturaEscolhida = 'Assinatura Atual';
        parametros.credito = 1;
        parametros.diariasRestantesContratadasDoPlanoAtual = 1;
        parametros.diariasRestantesNaoUtilizadasDoPlanoAtual = 1;
        parametros.diferencaValorLiquido = 1;
        parametros.idDoCaso = caso.Id;
        parametros.multaNaoCompensatoria = 1;
        parametros.multaPermanenciaMinima = 1;
        parametros.priceBookEntryNovoPlano = pbEntryNovoPlano;
        parametros.quantidadeDiariasDowngrade = 1;
        parametros.saldoDevedor = 1;
        parametros.totalCiclosNovoPlano = 1;
        parametros.valorLiquidoUnitarioPlanoAtualAlterado = 1;
        parametros.valorLiquidoUnitarioPlanoDowngrade = 1;
        parametros.cicloAtual = 2;
        parametros.totalCiclos = 12;

        Test.startTest();
        new DowngradeAssinaturaUseCase(parametros).executar();
        Test.stopTest();

        SBQQ__Quote__c cotacaoDowngrade = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Type__c =: QuotePickListsValues.DOWNGRADE LIMIT 1];
        SBQQ__QuoteLine__c linhaCotacaoDowngrade = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__Number__c = 1 AND SBQQ__Quote__c =: cotacaoDowngrade.Id];
        SBQQ__QuoteLine__c linhaPlanoAtualDowngrade = [SELECT Id, IdVindiItemAssinaturaDesconto__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Number__c = 2 AND SBQQ__Quote__c =: cotacaoDowngrade.Id];
        SBQQ__Subscription__c assinaturaDowngrade = [SELECT Id FROM SBQQ__Subscription__c WHERE SBQQ__OriginalQuoteLine__c =: linhaCotacaoDowngrade.Id];

        Assert.isNotNull(cotacaoDowngrade);
        Assert.isNotNull(linhaCotacaoDowngrade);
        Assert.isNotNull(assinaturaDowngrade);
        Assert.areEqual('9006279', linhaPlanoAtualDowngrade.IdVindiItemAssinaturaDesconto__c, 'O desconto do cupom deve ser replicado para a nova linha de cotação');
    }
}