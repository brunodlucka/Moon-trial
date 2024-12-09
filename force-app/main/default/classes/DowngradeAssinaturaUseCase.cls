/**
 * UseCase chamada pela DowngradeAssinaturaController para realizar as criações e atualizações nos objetos do SF pertinentes ao processo de Downgrade.
 * Autor: Leonardo Barão
 * Data: 05/04/2024
 */
public class DowngradeAssinaturaUseCase {
    Parametros parametros;

    Id linhaCotacaoNovoPlanoId;
    SBQQ__Subscription__c assinaturaDowngrade;

    ContactRepository contactRepo;
    ProductRepository productRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    SubscriptionRepository subRepo;

    public DowngradeAssinaturaUseCase(Parametros parametros) { 
        this.parametros = parametros;
        this.contactRepo = new ContactRepository();
        this.productRepo = new ProductRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.subRepo = new SubscriptionRepository();
    }

    public void executar() {
        Savepoint sp = Database.setSavepoint();
        try {
            criarCotacao();
            atualizarAssinaturaAtual();
            criarAssinaturaDowngrade();
            executarUseCaseDeRenovacaoDeAssinaturas();
        } catch (Exception ex) {
            Database.rollback(sp);
            throw ex;
        }
    }

    private void criarCotacao() {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c(
            Cliente_deseja_ser_fidelizado__c = true,
            SBQQ__Account__c = this.parametros.assinaturaAtual.SBQQ__Account__c,
            SBQQ__PriceBook__c = this.parametros.priceBookEntryNovoPlano.Pricebook2Id,
            SBQQ__PricebookId__c = this.parametros.priceBookEntryNovoPlano.Pricebook2Id,
            SBQQ__PrimaryContact__c = obterContatoPrincipal().Id,
            SBQQ__Primary__c = true,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__Status__c = QuotePickListsValues.DRAFT,
            SBQQ__Type__c = QuotePickListsValues.DOWNGRADE
        );
        this.quoteRepo.cadastrar(cotacao);

        List<SBQQ__QuoteLine__c> linhasCotacao = new List<SBQQ__QuoteLine__c>();

        SBQQ__QuoteLine__c linhaNovoPlano = new SBQQ__QuoteLine__c(
            SBQQ__DefaultSubscriptionTerm__c = this.parametros.totalCiclosNovoPlano,
            SBQQ__ListPrice__c = this.parametros.valorLiquidoUnitarioPlanoDowngrade,
            SBQQ__Number__c = 1,
            SBQQ__PricebookEntryId__c = this.parametros.priceBookEntryNovoPlano.Id,
            SBQQ__Product__c = this.parametros.priceBookEntryNovoPlano.Product2Id,
            SBQQ__Quantity__c = this.parametros.quantidadeDiariasDowngrade,
            SBQQ__Quote__c = cotacao.Id
        );
        linhasCotacao.add(linhaNovoPlano);

        if (this.parametros.totalMultas() > 0) {
            SBQQ__QuoteLine__c linhaMulta = new SBQQ__QuoteLine__c(
                SBQQ__DefaultSubscriptionTerm__c = this.parametros.totalCiclosNovoPlano,
                SBQQ__ListPrice__c = this.parametros.totalMultas(),
                SBQQ__Number__c = 2,
                SBQQ__Product__c = obterProdutoMulta().Id,
                SBQQ__Quantity__c = 1,
                SBQQ__Quote__c = cotacao.Id
            );
            linhasCotacao.add(linhaMulta);
        }

        List<SBQQ__QuoteLine__c> quoteLines = (List<SBQQ__QuoteLine__c>) this.quoteLineRepo.cadastrar(linhasCotacao);
        this.linhaCotacaoNovoPlanoId = quoteLines[0].Id;
    }

    private void atualizarAssinaturaAtual() {
        this.parametros.assinaturaAtual.DiariasNaoUtilizadas__c = this.parametros.diariasRestantesNaoUtilizadasDoPlanoAtual;
        this.parametros.assinaturaAtual.Multa__c = this.parametros.totalMultas();
        this.parametros.assinaturaAtual.SBQQ__NetPrice__c = this.parametros.valorLiquidoUnitarioPlanoAtualAlterado;
        this.parametros.assinaturaAtual.SBQQ__Quantity__c = this.parametros.diariasRestantesContratadasDoPlanoAtual;
        this.parametros.assinaturaAtual.UnitPrice_SAP__c = this.parametros.diariasRestantesNaoUtilizadasDoPlanoAtual > 0 ? this.parametros.diferencaValorLiquido : this.parametros.saldoDevedor;
        this.parametros.assinaturaAtual.Status__c = this.parametros.diariasRestantesNaoUtilizadasDoPlanoAtual > 0 ? SubscriptionPickListsValues.ATIVO : SubscriptionPickListsValues.CANCELADO_POR_DOWNGRADE;
        this.subRepo.atualizar(this.parametros.assinaturaAtual);
    }

    private void criarAssinaturaDowngrade() {
        SBQQ__Subscription__c subDowngrade = new SBQQ__Subscription__c(
            SBQQ__Account__c = this.parametros.assinaturaAtual.SBQQ__Account__c,
            SBQQ__Contract__c = this.parametros.assinaturaAtual.SBQQ__Contract__c,
            SBQQ__ListPrice__c = this.parametros.valorLiquidoUnitarioPlanoDowngrade,
            SBQQ__NetPrice__c = this.parametros.valorLiquidoUnitarioPlanoDowngrade,
            SBQQ__OriginalQuoteLine__c = this.linhaCotacaoNovoPlanoId,
            SBQQ__QuoteLine__c = this.linhaCotacaoNovoPlanoId,
            SBQQ__Product__c = this.parametros.priceBookEntryNovoPlano.Product2Id,
            SBQQ__Quantity__c = this.parametros.quantidadeDiariasDowngrade,
            // SBQQ__SubscriptionEndDate__c = this.parametros.assinaturaAtual.SBQQ__EndDate__c,
            SBQQ__SubscriptionStartDate__c = Date.today(),
            Status__c = SubscriptionPickListsValues.ATIVO
        );
        this.assinaturaDowngrade = (SBQQ__Subscription__c) this.subRepo.cadastrar(subDowngrade);
    }

    private void executarUseCaseDeRenovacaoDeAssinaturas() {
        new AssinaturaParaRenovacaoUseCase(
            this.parametros.assinaturaAtual,
            this.assinaturaDowngrade,
            this.parametros.assinaturaEscolhida,
            this.parametros.multaNaoCompensatoria,
            this.parametros.multaPermanenciaMinima,
            this.parametros.credito,
            this.parametros.idDoCaso,
            this.parametros.quantidadeDiariasDowngrade
        ).executar();
    }

    private Contact obterContatoPrincipal() {
        return this.contactRepo.obterContatoPrincipalDa(this.parametros.assinaturaAtual.SBQQ__Account__c);
    }

    private Product2 obterProdutoMulta() {
        return this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA);
    }

    public class Parametros {
        public SBQQ__Subscription__c assinaturaAtual { get; set; }
        public PricebookEntry priceBookEntryNovoPlano { get; set; }
        public Decimal valorLiquidoUnitarioPlanoDowngrade { get; set; }
        public Decimal valorLiquidoUnitarioPlanoAtualAlterado { get; set; }
        public Decimal diferencaValorLiquido { get; set; }
        public Decimal saldoDevedor { get; set; }
        public Decimal credito { get; set; }
        public Decimal multaNaoCompensatoria { get; set; }
        public Decimal multaPermanenciaMinima { get; set; }
        public Integer totalCiclosNovoPlano { get; set; }
        public Integer quantidadeDiariasDowngrade { get; set; }
        public Integer diariasRestantesNaoUtilizadasDoPlanoAtual { get; set; }
        public Integer diariasRestantesContratadasDoPlanoAtual { get; set; }
        public String assinaturaEscolhida { get; set; }
        public String idDoCaso { get; set; }

        public Decimal totalMultas() {
            return this.multaNaoCompensatoria ?? 0 + this.multaPermanenciaMinima ?? 0;
        }
    }
}