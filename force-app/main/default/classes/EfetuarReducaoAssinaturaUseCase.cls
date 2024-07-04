public class EfetuarReducaoAssinaturaUseCase {
    public static final String CREDITO = 'Crédito';
    public static final String REDUCAO = 'Redução';
    public static final String REDUCAO_TEMPORARIA = 'Temporária';

    SubscriptionRepository subscriptionRepo;
    AccountRepository accRepo;
    AssetRepository assetRepo;
    QuoteRepository quoteRepo;
    CaseRepository caseRepo;
    QuoteLineRepository quoteLineRepo;
    ProductRepository productRepo;
    PricebookRepository pricebookRepo;
    ContractRepository contractRepo;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallout;
    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;
    AssinaturaSAPCallout assinaturaSAPCallout;
    ParametroProcesso parametros;
    Log log;
    TokenSAP token;
    Decimal creditoTotal;

    public EfetuarReducaoAssinaturaUseCase(ParametroProcesso parametros) {
        this.log = new Log();
        this.parametros = parametros;
        this.creditoTotal = this.parametros.credito;
        this.subscriptionRepo = new SubscriptionRepository();
        this.accRepo = new AccountRepository();
        this.assetRepo = new AssetRepository();
        this.quoteRepo = new QuoteRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.productRepo = new ProductRepository();
        this.pricebookRepo = new PricebookRepository();
        this.contractRepo = new ContractRepository();
        this.produtoAssinaturaVindiCallout = new ProdutoAssinaturaVindiCallout(log);
        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(log);
        this.assinaturaSAPCallout = new AssinaturaSAPCallout(log);
        this.caseRepo = new CaseRepository();
        this.token = new TokenSAP(this.log);
    }

    public void iniciar() {
        SBQQ__Subscription__c assinatura = subscriptionRepo.obterPorId(this.parametros.assinaturaId);
        SBQQ__QuoteLine__c linhaMulta = new SBQQ__QuoteLine__c();
        linhaMulta.SBQQ__Product__c = productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA).Id;

        Contract contrato = contractRepo.obterPor(assinatura.SBQQ__Contract__c);
        realizarOperacoesVindi(assinatura);
        realizarOperacoesSap(assinatura, contrato, linhaMulta);
        realizarOperacoesSalesforce(assinatura, contrato, linhaMulta);
        this.log.setCasoId(this.parametros.casoId);
        this.log.setContaId(assinatura?.SBQQ__Account__c);
        this.log.salvar();
    }

    private void realizarOperacoesSap(SBQQ__Subscription__c assinatura, Contract contrato, SBQQ__QuoteLine__c linhaMulta) {
        try {
            consultarEAtualizarAssinaturaNoSAP(assinatura, contrato);

            if (temValorDeMulta()) {
                montarParametrosEntradaDeGerarParcelaEEnviarParaSAP(contrato, assinatura, linhaMulta);
            }
        } catch (Exception ex) {
            System.debug('Erro na integração com o SAP: ' + ex.getMessage());
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Contract contrato, SBQQ__QuoteLine__c linhaMulta) {
        SBQQ__QuoteLine__c linha = criarCotacao(assinatura, linhaMulta);
        permitirAlterarEstruturaDePacote(contrato);
        cancelarAssets();
        atualizarAssinatura(assinatura, linha);
        atualizarCasoReducao();
        lancarEventoDeAtribuicaoDeCredito(assinatura.SBQQ__ListPrice__c);
    }

    private void atualizarCasoReducao() {
        Case casoReducao = new Case();
        casoReducao.Id = this.parametros.casoId;
        casoReducao.Status = CasePickListsValues.FINALIZADO;
        casoReducao.Assinatura__c = this.parametros.assinaturaId;
        casoReducao.Credito__c = this.creditoTotal;
        casoReducao.Multa_nao_compensatoria__c = this.parametros.multaNaoCompensatoria > 0 ? this.parametros.multaNaoCompensatoria : this.parametros.multaNaoCompensatoriaIsentada;
        casoReducao.Multa_por_permanencia_minima__c = this.parametros.multaPermanenciaMinima;
        casoReducao.Saldo_Final__c = this.parametros.novoValorTotal;
        casoReducao.DiariasAlteradas__c = this.parametros.diariasAlteradas;
        casoReducao.TipoDeManutencao__c = this.parametros.tipoReducao;
        update casoReducao;
    }

    private void lancarEventoDeAtribuicaoDeCredito(Decimal precoLista) {
        Atribuicao_Credito_Event__e event = new Atribuicao_Credito_Event__e();
        event.CasoId__c = this.parametros.casoId;
        event.Credito__c = this.creditoTotal;
        event.Reducao__c = true;
        event.ValorAbatimentoFaturas__c = this.parametros.valorAbatimentoFaturas;
        event.ValorDescontoMensalidade__c = this.parametros.valorDescontoMensalidade;
        
        Database.SaveResult sr = EventBus.publish(event);    
    }

    // *Alteramos o valor do campo SBQQ__PreserveBundleStructureUponRenewals__c para permitir realizar a atualização da Assinatura
    private void permitirAlterarEstruturaDePacote(Contract contrato) {
        contrato.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        contractRepo.atualizar(contrato);
    }

    private Boolean temValorDeMulta() {
        return this.parametros.multa() > 0;
    }

    private void montarParametrosEntradaDeGerarParcelaEEnviarParaSAP(Contract contrato, SBQQ__Subscription__c assinatura, SBQQ__QuoteLine__c linhaMulta) {
        Account conta = accRepo.obterPorId(contrato.AccountId);

        GerarParcelaMultaSAPUseCase.ParametrosEntrada parametrosEntradaParcelaSAP = new GerarParcelaMultaSAPUseCase.ParametrosEntrada();
        parametrosEntradaParcelaSAP.conta = conta;
        parametrosEntradaParcelaSAP.linha = linhaMulta;
        parametrosEntradaParcelaSAP.contrato = contrato;
        parametrosEntradaParcelaSAP.log = this.log;
        parametrosEntradaParcelaSAP.token = this.token;
        parametrosEntradaParcelaSAP.totalMultas = this.parametros.multa().setScale(2);
        parametrosEntradaParcelaSAP.assinatura = assinatura;
        parametrosEntradaParcelaSAP.controlAccount = assinatura.SBQQ__Product__r?.Control_Account__c?.toPlainString();
        parametrosEntradaParcelaSAP.categoriaSAP = assinatura.SBQQ__Product__r.Categoria_SAP__c;

        new GerarParcelaMultaSAPUseCase(parametrosEntradaParcelaSAP).iniciar();
    }

    private void consultarEAtualizarAssinaturaNoSAP(SBQQ__Subscription__c assinatura, Contract contrato) {
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(contrato.Id_Assinatura_SAP__c);
        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
        subscriptionStatus.Status = 'asOnHold';
        this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionStatus);

        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();

        for (AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()) {
            if (item.ItemNo == assinatura.SBQQ__Product__r.IdSAP__c) {
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(this.parametros.novaQuantidadeDiarias(), item.UnitPrice, item.U_PriceBefDi, item));
            } else if (item.ItemNo == this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO).IdSAP__c) {
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(item.PlannedQuantity, this.parametros.multa(), this.parametros.multa(), item));
            }
        }
        subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;

        this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionDados);

        subscriptionStatus.Status = 'asApproved';
        this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionStatus);
    }

    private void atualizarAssinatura(SBQQ__Subscription__c assinatura, SBQQ__QuoteLine__c linha){
        Decimal valorTotalLiquidoDaAssinaturaAntesDaAlteracao = assinatura.Valor_Total_Liquido_da_Assinatura__c;
        Decimal preco = new PricebookEntryRepository().obterPor(assinatura.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c).UnitPrice;
        List<SBQQ__Subscription__c> assinaturasAtualizar = new List<SBQQ__Subscription__c>();

        if (this.parametros.tipoReducao != REDUCAO_TEMPORARIA) {
            assinatura.SBQQ__RenewalQuantity__c = this.parametros.novaQuantidadeDiarias();
        }

        assinatura.SBQQ__Quantity__c = this.parametros.novaQuantidadeDiarias();
        assinatura.Multa__c = this.parametros.multa();
        assinatura.DiariasNaoUtilizadas__c = diariasNaoUtilizadas();
        assinatura.SBQQ__ListPrice__c = preco;
        assinatura.SBQQ__SpecialPrice__c = preco;
        assinatura.SBQQ__RegularPrice__c = preco;
        assinatura.SBQQ__CustomerPrice__c = assinatura.SBQQ__NetPrice__c;
        assinatura.SBQQ__QuoteLine__c = linha.id;
        assinatura.UnitPrice_SAP__c = calcularUnitPriceSAP(assinatura, valorTotalLiquidoDaAssinaturaAntesDaAlteracao);
        assinaturasAtualizar.add(assinatura);
        subscriptionRepo.atualizar(assinaturasAtualizar);
    }

    private Decimal calcularUnitPriceSAP(SBQQ__Subscription__c assinatura, Decimal valorTotalLiquidoDaAssinaturaAntesDaAlteracao) {
        return (valorTotalLiquidoDaAssinaturaAntesDaAlteracao - (assinatura.SBQQ__NetPrice__c * assinatura.SBQQ__Quantity__c)).setScale(2);
    }

    private void cancelarAssets() {
        List<String> assetStatus = new List<String>();
        
        // se for uma redução vinda da aprovação, atualiza os ativos com status EM PROCESSAMENTO, se não atualiza os status DISPONIVEL e INDISPONIVEL.
        if (this.parametros.processoAprovacao) { assetStatus = new List<String> { AssetPickListsValues.EM_PROCESSAMENTO }; }
        else { assetStatus = new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL }; }

        List<Asset> assets = this.assetRepo.obterPorManutencaoTemporaria(this.parametros.assinaturaId, assetStatus, this.parametros.diariasAlteradas);
        List<Asset> ativosParaAtualizar = new List<Asset>();

        for (Asset asset : assets) {
            Asset ativo = new Asset();
            ativo.Id = asset.Id;
            ativo.Status = AssetPickListsValues.CANCELADO_POR_REDUCAO;
            if (this.parametros.tipoReducao == REDUCAO_TEMPORARIA) { ativo.Manutencao_temporaria__c = true; }
            ativosParaAtualizar.add(ativo);
        }

        this.assetRepo.atualizar(ativosParaAtualizar);
    }

    private SBQQ__QuoteLine__c criarCotacao(SBQQ__Subscription__c assinatura, SBQQ__QuoteLine__c linhaMulta) {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
        cotacao.SBQQ__PricebookId__c = this.pricebookRepo.obterPricebookPadrao().Id;
        cotacao.SBQQ__Account__c = assinatura.SBQQ__Account__c;
        cotacao.SBQQ__StartDate__c = Date.today();
        cotacao.SBQQ__SubscriptionTerm__c = this.parametros.ciclosRestantes();
        cotacao.SBQQ__Type__c = REDUCAO;
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        this.quoteRepo.cadastrar(cotacao);

        List<SBQQ__QuoteLine__c> linhasDeCotacao = new List<SBQQ__QuoteLine__c>();

        SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
        linha.SBQQ__PricebookEntryId__c = assinatura.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c;
        linha.SBQQ__Quote__c = cotacao.Id;
        linha.SBQQ__Product__c = assinatura.SBQQ__ProductId__c;
        linha.SBQQ__DefaultSubscriptionTerm__c = this.parametros.ciclosRestantes();
        linha.IdVindiItemAssinatura__c = assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        linha.SBQQ__Number__c = 1;
        linha.SBQQ__Quantity__c = this.parametros.novaQuantidadeDiarias();
        linha.SBQQ__AdditionalDiscountAmount__c = this.creditoTotal / this.parametros.novaQuantidadeDiarias();
        linhasDeCotacao.add(linha);

        if (temValorDeMulta()) {
            linhaMulta.SBQQ__ListPrice__c = this.parametros.multa();
            linhaMulta.SBQQ__Quote__c = cotacao.Id;
            linhaMulta.SBQQ__DefaultSubscriptionTerm__c = this.parametros.ciclosRestantes();
            linhaMulta.SBQQ__Quantity__c = 1;
            linhaMulta.SBQQ__Number__c = 2;
            linhaMulta.IdVindiItemAssinatura__c = assinatura.Id_Multa_Vindi__c;
    
            linhasDeCotacao.add(linhaMulta);
        }

        this.quoteLineRepo.cadastrar(linhasDeCotacao);

        return linha;
    }

    private Integer diariasNaoUtilizadas() {
        List<String> assetStatus = new List<String> { AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL };
        List<Asset> assets = this.assetRepo.obterPor(this.parametros.assinaturaId, assetStatus, parametros.diariasContratadas);
        return assets.size();
    }

    private void realizarOperacoesVindi(SBQQ__Subscription__c assinatura) {
        atualizarQuantidadeDeProdutos(assinatura);

        if (temValorDeMulta()) {
            inserirProdutoMultaNaAssinatura(assinatura);
        }

        new AplicarDescontoAssinaturaVindiUseCase(assinatura, this.log, parametros).executar();
    }

    private void atualizarQuantidadeDeProdutos(SBQQ__Subscription__c assinatura) {
        ProdutoAssinaturaVindiCallout.ProductItemBase productItem = new ProdutoAssinaturaVindiCallout.ProductItemBase();
        productItem.id = assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        productItem.status = 'active';
        productItem.quantity = this.parametros.novaQuantidadeDiarias();

        this.produtoAssinaturaVindiCallout.atualizarQuantidadeProduto(productItem);
    }

    private void inserirProdutoMultaNaAssinatura(SBQQ__Subscription__c assinatura) {
        Product2 produtoMulta = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA);

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.product_id = Integer.valueOf(produtoMulta.IdVindi__c);
        productItem.subscription_id = Integer.valueOf(assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        productItem.cycles = this.parametros.ciclosRestantes();
        productItem.quantity = 1;
        productItem.pricing_schema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        productItem.pricing_schema.price = this.parametros.precoMultas();
        productItem.pricing_schema.schema_type = 'per_unit';

        ProdutoAssinaturaVindiCallout.ProductItemResponse productItemResponse = this.produtoAssinaturaVindiCallout.adicionarProdutoNaAssinatura(productItem);
        assinatura.Id_Multa_Vindi__c = productItemResponse.product_item.id;
    }

    public class ParametroProcesso {
        public String assinaturaId {get; set;}
        public Integer diariasContratadas {get; set;}
        public Integer diariasAlteradas {get; set;}
        public Decimal multaNaoCompensatoria {get; set;}
        public Decimal multaNaoCompensatoriaIsentada {get; set;}
        public Decimal multaPermanenciaMinima {get; set;}
        public Decimal credito {get; set;}
        public Integer totalCiclos {get; set;}
        public Integer cicloAtual {get; set;}
        public Decimal novoValorTotal {get; set;}
        public Decimal novaMensalidade {get; set;}
        public String casoId {get; set;}
        public String tipoReducao {get; set;}
        public Boolean processoAprovacao {get; set;}
        public Decimal valorAbatimentoFaturas { get; set; }
        public Decimal valorDescontoMensalidade { get; set; }

        public Integer novaQuantidadeDiarias(){
            return diariasContratadas - diariasAlteradas;
        }

        public Decimal multa() {
            return multaNaoCompensatoria + multaPermanenciaMinima;
        }

        public Integer ciclosRestantes(){
            return totalCiclos - cicloAtual;
        }

        public Decimal precoMultas(){
            return this.multa() / this.ciclosRestantes();
        }
    }
}