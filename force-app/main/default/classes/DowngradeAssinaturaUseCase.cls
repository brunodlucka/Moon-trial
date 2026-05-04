/**
 * UseCase chamada pela DowngradeAssinaturaController para realizar as criações e atualizações nos objetos do SF pertinentes ao processo de Downgrade.
 * Autor: Leonardo Barão
 * Data: 05/04/2024
 */
public class DowngradeAssinaturaUseCase {
    Parametros parametros;

    SBQQ__QuoteLine__c linhaCotacaoProdutoNovo;
    
    SBQQ__Subscription__c assinaturaDowngrade;
    SBQQ__Subscription__c assinaturaAtual;
    Case casoDowngrade;

    Id linhaCotacaoNovoPlanoId;
    Id linhaCotacaoNovoAtualId;
    Id linhaCotacaoPlanoAtualAntigoId;

    Decimal valorPagoTotal;
    Decimal creditoInicial;

    ItemDeManutencaoFactory factoryItemDeManutencao;
    Item_de_manutencao__c itemDeManutencaoMulta;
    Item_de_manutencao__c itemDeManutencaoValoresPagos;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidadeProdutoAtual;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMensalidadeProdutoNovo;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;
    Item_de_manutencao__c itemDeManutencaoDiariasReduzidas;

    ContactRepository contactRepo;
    ProductRepository productRepo;
    QuoteRepository quoteRepo;
    QuoteLineRepository quoteLineRepo;
    SubscriptionRepository subRepo;
    CaseRepository caseRepo;
    CartaDeCreditoRepository cartaDeCreditoRepo;
    ResgateRepository resgateRepo;
    ResgateDeCreditoRepository resgateDeCredRepo;
    ItemDeManutencaoRepository itemDeManutRepo;


    public DowngradeAssinaturaUseCase(Parametros parametros) { 
        this.parametros = parametros;
        this.valorPagoTotal = parametros.valorPago;
        this.contactRepo = new ContactRepository();
        this.productRepo = new ProductRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.subRepo = new SubscriptionRepository();
        this.caseRepo = new CaseRepository();
        this.cartaDeCreditoRepo = new CartaDeCreditoRepository();
        this.resgateRepo = new ResgateRepository();
        this.resgateDeCredRepo = new ResgateDeCreditoRepository();
        this.itemDeManutRepo = new ItemDeManutencaoRepository();
    }

    public void executar() {
        Savepoint sp = Database.setSavepoint();
        try {
            obterObjetos();
            criarCotacao();
            atualizarAssinaturaAtual();
            criarAssinaturaDowngrade();
            executarUseCaseDeRenovacaoDeAssinaturas();
            criarCreditosEDebitos();
            atualizarDescontosRetencao();
        } catch (Exception ex) {
            System.debug('Exception DownAssinaturaUseCase >>> ' + ex.getMessage());
            System.debug(ex.getStackTraceString());
            
            Database.rollback(sp);
            throw ex;
        }
    }

    private void obterObjetos() {
        this.assinaturaAtual = this.subRepo.obterPorId(this.parametros.assinaturaAtual.Id);
        this.casoDowngrade = this.caseRepo.obterPorId(this.parametros.idDoCaso);
        this.linhaCotacaoPlanoAtualAntigoId = this.assinaturaAtual.SBQQ__QuoteLine__c;
    }

    private void criarCreditosEDebitos() {
        List<Item_de_manutencao__c> itensDeManutencao = new List<Item_de_manutencao__c>();

        this.factoryItemDeManutencao = new ItemDeManutencaoFactory(this.assinaturaAtual, this.casoDowngrade);

        if (temValorDeMulta()) {
            this.itemDeManutencaoMulta = this.factoryItemDeManutencao.definirItemDeMulta(this.parametros.totalCiclosNovoPlano, this.parametros.totalMultas(), this.assinaturaAtual.DiariasNaoUtilizadas__c.intValue());
            this.itemDeManutencaoMulta.QuoteLine__c = this.linhaCotacaoPlanoAtualAntigoId;
            itensDeManutencao.add(this.itemDeManutencaoMulta);
        }

        this.creditoInicial = this.parametros.credito.setScale(2, RoundingMode.DOWN);
        
        if (this.creditoInicial > 0) {
            // cria a carta de crédito com valor inicial
            CartaDeCreditoFactory.Parametros parametrosCarta = new CartaDeCreditoFactory.Parametros();
            parametrosCarta.caso = this.casoDowngrade;
            parametrosCarta.credito = this.creditoInicial;
            Carta_de_Credito__c cartaCreditoDowngrade = new CartaDeCreditoFactory(parametrosCarta).criarCartaDeCreditoParaUpgradeDowngrade();
            this.cartaDeCreditoRepo.cadastrar(cartaCreditoDowngrade);

            if (cartaCreditoDowngrade.Id != null) {
                Decimal valorMultaRecalc = this.itemDeManutencaoMulta != null ? this.itemDeManutencaoMulta.ValorTotal__c : 0;

                Decimal creditoParaAbater = this.creditoInicial;
                
                SBQQ__QuoteLine__c linhaCotacaoProdutoAtual = new SBQQ__QuoteLine__c(
                    Id = this.linhaCotacaoNovoAtualId,
<<<<<<< HEAD
                    SBQQ__ListPrice__c = this.assinaturaAtual.SBQQ__ListPrice__c,
                    SBQQ__NetPrice__c = this.assinaturaAtual.SBQQ__NetPrice__c
=======
                    SBQQ__ListPrice__c = this.assinaturaAtual.SBQQ__QuoteLine__r.SBQQ__ListPrice__c,
                    SBQQ__NetPrice__c = this.assinaturaAtual.SBQQ__QuoteLine__r.SBQQ__NetPrice__c
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                );

                SBQQ__QuoteLine__c linhaProdNovo = new SBQQ__QuoteLine__c(
                    Id = this.linhaCotacaoNovoPlanoId,
                    SBQQ__ListPrice__c = this.parametros.valorLiquidoUnitarioPlanoDowngrade,
                    SBQQ__NetPrice__c = this.parametros.valorLiquidoUnitarioPlanoDowngrade
                );

                CalcularAbatimentoAssinaturaUseCase calculadora = new CalcularAbatimentoAssinaturaUseCase(linhaCotacaoProdutoAtual, linhaProdNovo, this.casoDowngrade, creditoParaAbater, this.parametros.totalCiclosNovoPlano, valorMultaRecalc, this.parametros.diariasRestantesContratadasDoPlanoAtual, this.parametros.quantidadeDiariasDowngrade);
                calculadora.executar();

                // cria o resgate de consumo de credito para vincular aos resgates de credito
                Resgate__c resgateReducao = new ResgateFactory().criarResgate(cartaCreditoDowngrade, ResgateTipoDeRegistro.CONSUMO_CREDITO);
                this.resgateRepo.cadastrar(resgateReducao);

                if (resgateReducao.Id != null) {
                    List<Resgate_de_Credito__c> resgatesDeCredito = new List<Resgate_de_Credito__c>();

                    if (calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoAtual != null) {
                        this.itemDeManutencaoAbatimentoMensalidadeProdutoAtual = calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoAtual;
                        this.itemDeManutencaoAbatimentoMensalidadeProdutoAtual.CartaDeCredito__c = cartaCreditoDowngrade.Id;
                        itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalidadeProdutoAtual);
                        resgatesDeCredito.add(gerarResgateCredito(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_ATUAL, cartaCreditoDowngrade.Id, resgateReducao.Id, cartaCreditoDowngrade.Conta__c, this.itemDeManutencaoAbatimentoMensalidadeProdutoAtual.ValorTotal__c));
                    }

                    if (calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoNovo != null) {
                        this.itemDeManutencaoAbatimentoMensalidadeProdutoNovo = calculadora.itemDeManutencaoAbatimentoMensalidadeProdutoNovo;
                        this.itemDeManutencaoAbatimentoMensalidadeProdutoNovo.CartaDeCredito__c = cartaCreditoDowngrade.Id;
                        itensDeManutencao.add(this.itemDeManutencaoAbatimentoMensalidadeProdutoNovo);
                        resgatesDeCredito.add(gerarResgateCredito(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE_NOVO, cartaCreditoDowngrade.Id, resgateReducao.Id, cartaCreditoDowngrade.Conta__c, this.itemDeManutencaoAbatimentoMensalidadeProdutoNovo.ValorTotal__c));
                    }

                    if (calculadora.itemDeManutencaoAbatimentoMulta != null) {
                        this.itemDeManutencaoAbatimentoMulta = calculadora.itemDeManutencaoAbatimentoMulta;
                        this.itemDeManutencaoAbatimentoMulta.CartaDeCredito__c = cartaCreditoDowngrade.Id;
                        itensDeManutencao.add(this.itemDeManutencaoAbatimentoMulta);
                        resgatesDeCredito.add(gerarResgateCredito(ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MULTA, cartaCreditoDowngrade.Id, resgateReducao.Id, cartaCreditoDowngrade.Conta__c, this.itemDeManutencaoAbatimentoMulta.ValorTotal__c));
                    }

                    if (!resgatesDeCredito.isEmpty()) this.resgateDeCredRepo.cadastrar(resgatesDeCredito);
                }

                this.itemDeManutencaoValoresPagos = this.factoryItemDeManutencao.definirItemValoresPagos(this.valorPagoTotal, this.parametros.ciclosPagos, this.assinaturaAtual.SBQQ__Quantity__c.intValue(), this.creditoInicial);
                this.itemDeManutencaoValoresPagos.CartaDeCredito__c = cartaCreditoDowngrade.Id;
                itensDeManutencao.add(this.itemDeManutencaoValoresPagos);
            }
        }

        this.itemDeManutencaoDiariasReduzidas = this.factoryItemDeManutencao.definirItemDiariasReduzidas(this.assinaturaAtual.SBQQ__NetPrice__c, this.parametros.quantidadeDiariasDowngrade, this.parametros.cicloAtual, this.parametros.totalCiclos);
        itensDeManutencao.add(this.itemDeManutencaoDiariasReduzidas);

        if (!itensDeManutencao.isEmpty()) this.itemDeManutRepo.cadastrar(itensDeManutencao);
    }    

    private void atualizarDescontosRetencao() {
        List<Item_de_manutencao__c> descontosRetencao = this.itemDeManutRepo.obterDescontosDeRetencaoDaAssinatura(this.assinaturaAtual.Id);
        List<Item_de_manutencao__c> descontosRetencaoParaAtualizar = new List<Item_de_manutencao__c>();

        if (this.parametros.diariasRestantesContratadasDoPlanoAtual > 0) {
            for (Item_de_manutencao__c desconto : descontosRetencao) {
                Decimal valorUtilizado = desconto.ValorUtilizado__c ?? 0;
                Decimal novoValorTotal = obterValorMensalVindi() * (desconto.ValorPercentual__c / 100) * desconto.CiclosRestantes__c;
                desconto.ValorTotal__c = novoValorTotal + valorUtilizado;
                desconto.Valor__c = desconto.ValorTotal__c / desconto.CiclosTotais__c;
                descontosRetencaoParaAtualizar.add(desconto);
            }
        }

        if (!descontosRetencaoParaAtualizar.isEmpty()) this.itemDeManutRepo.atualizar(descontosRetencaoParaAtualizar);
    }

    private Decimal obterValorMensalVindi() {
        return (this.assinaturaAtual.SBQQ__NetPrice__c / this.assinaturaAtual.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c).setScale(2, RoundingMode.DOWN) * this.parametros.diariasRestantesContratadasDoPlanoAtual;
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
            SBQQ__Number__c = 1,
            SBQQ__PricebookEntryId__c = this.parametros.priceBookEntryNovoPlano.Id,
            SBQQ__Product__c = this.parametros.priceBookEntryNovoPlano.Product2Id,
            SBQQ__Quantity__c = this.parametros.quantidadeDiariasDowngrade,
            IdVindiItemAssinaturaDesconto__c = this.assinaturaAtual.SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
            SBQQ__Quote__c = cotacao.Id
        );
        linhasCotacao.add(linhaNovoPlano);

        SBQQ__QuoteLine__c linhaPlanoAtual = new SBQQ__QuoteLine__c(
            SBQQ__DefaultSubscriptionTerm__c = this.assinaturaAtual.SBQQ__OriginalQuoteLine__r.CiclosDePagamento__c,
            SBQQ__Number__c = 2,
            SBQQ__Product__c = this.parametros.assinaturaAtual.SBQQ__Product__c,
            SBQQ__Quantity__c = this.parametros.diariasRestantesContratadasDoPlanoAtual,
<<<<<<< HEAD
            SBQQ__ListPrice__c = this.assinaturaAtual.SBQQ__ListPrice__c,
            SBQQ__NetPrice__c = this.assinaturaAtual.SBQQ__NetPrice__c,
=======
            SBQQ__ListPrice__c = this.assinaturaAtual.SBQQ__QuoteLine__r.SBQQ__ListPrice__c,
            SBQQ__NetPrice__c = this.assinaturaAtual.SBQQ__QuoteLine__r.SBQQ__NetPrice__c,
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            SBQQ__Quote__c = cotacao.Id,
            IdVindiItemAssinatura__c = this.assinaturaAtual.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c,
            IdVindiItemAssinaturaDesconto__c = this.assinaturaAtual.SBQQ__QuoteLine__r.IdVindiItemAssinaturaDesconto__c,
            DocEntry__c = this.assinaturaAtual.SBQQ__QuoteLine__r.DocEntry__c,
            DocNum__c = this.assinaturaAtual.SBQQ__QuoteLine__r.DocNum__c,
            TransNum__c = this.assinaturaAtual.SBQQ__QuoteLine__r.TransNum__c
        );
        linhasCotacao.add(linhaPlanoAtual);

        List<SBQQ__QuoteLine__c> quoteLines = (List<SBQQ__QuoteLine__c>) this.quoteLineRepo.cadastrar(linhasCotacao);
        this.linhaCotacaoNovoPlanoId = quoteLines[0].Id;
        this.linhaCotacaoNovoAtualId = quoteLines[1].Id;
    }

    private void atualizarAssinaturaAtual() {
        this.parametros.assinaturaAtual.DiariasNaoUtilizadas__c = this.parametros.diariasRestantesNaoUtilizadasDoPlanoAtual;
        this.parametros.assinaturaAtual.SBQQ__Quantity__c = this.parametros.diariasRestantesContratadasDoPlanoAtual;
        this.parametros.assinaturaAtual.Status__c = this.parametros.diariasRestantesContratadasDoPlanoAtual > 0 ? SubscriptionPickListsValues.ATIVO : SubscriptionPickListsValues.CANCELADO_POR_DOWNGRADE;
        this.parametros.assinaturaAtual.QuoteLineAnterior__c = this.parametros.assinaturaAtual.SBQQ__QuoteLine__c;
        this.parametros.assinaturaAtual.SBQQ__QuoteLine__c = this.linhaCotacaoNovoAtualId;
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
            SBQQ__SubscriptionStartDate__c = Date.today(),
            Status__c = SubscriptionPickListsValues.ATIVO,
            AssinaturaFutura__c = this.parametros.assinaturaAtual.AssinaturaFutura__c
        );
        this.assinaturaDowngrade = (SBQQ__Subscription__c) this.subRepo.cadastrar(subDowngrade);
    }

    private void executarUseCaseDeRenovacaoDeAssinaturas() {
        this.assinaturaDowngrade = this.subRepo.obterPorId(this.assinaturaDowngrade.Id);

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

    private Resgate_de_Credito__c gerarResgateCredito(Id tipoDeRegistroId, Id cartaCreditoId, Id resgateId, Id contaId, Decimal valor) {
        return new Resgate_de_Credito__c(
            RecordTypeId = tipoDeRegistroId,
            Carta_de_credito__c = cartaCreditoId,
            Resgate__c = resgateId,
            Conta__c = contaId,
            Valor_resgatado__c = valor
        );
    }

    private Contact obterContatoPrincipal() {
        return this.contactRepo.obterContatoPrincipalDa(this.parametros.assinaturaAtual.SBQQ__Account__c);
    }

    private Boolean temValorDeMulta() {
        return this.parametros.totalMultas() > 0;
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
        public Integer ciclosPagos { get; set; }
        public Decimal valorPago { get; set; }
        public Integer cicloAtual { get; set; }
        public Integer totalCiclos { get; set; }

        public Decimal totalMultas() {
            return this.multaNaoCompensatoria ?? 0 + this.multaPermanenciaMinima ?? 0;
        }
    }
}