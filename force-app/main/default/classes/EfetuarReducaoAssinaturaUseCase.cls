public class EfetuarReducaoAssinaturaUseCase {
    private static final String ASSINATURA_RENOVAVEL_NAO_ENCONTRADA = 'Não foi encontrado uma assinatura renovável';
    public static final String CREDITO = 'Crédito';
    public static final String REDUCAO = 'Redução';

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
    CartaDeCreditoRepository cartaRepo;
    ResgateRepository resgateRepo;
    ResgateDeCreditoRepository resgateCreditoRepo;
    TokenSAP token;

    public EfetuarReducaoAssinaturaUseCase(ParametroProcesso parametros) {
        this.log = new Log();
        this.parametros = parametros;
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
        this.cartaRepo = new CartaDeCreditoRepository();
        this.resgateRepo = new ResgateRepository();
        this.resgateCreditoRepo = new ResgateDeCreditoRepository();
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
        this.log.salvar();
    }

    private void realizarOperacoesSap(SBQQ__Subscription__c assinatura, Contract contrato, SBQQ__QuoteLine__c linhaMulta){
        consultarEAtualizarAssinaturaNoSAP(assinatura, contrato);

        if(temValorDeMulta()){
            montarParametrosEntradaDeGerarParcelaEEnviarParaSAP(contrato, assinatura, linhaMulta);
        }
    }

    private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Contract contrato, SBQQ__QuoteLine__c linhaMulta) {
        Case caso = caseRepo.obterPorId(this.parametros.casoId);
        SBQQ__QuoteLine__c linha = criarCotacao(assinatura, linhaMulta);
        permitirAlterarEstruturaDePacote(contrato);
        atualizarAssinatura(assinatura, linha);
        cancelarAssets();

        Carta_de_Credito__c cartaCredito = criarCartaDeCredito(caso, assinatura.SBQQ__QuoteLine__r.SBQQ__ListPrice__c);

        if(cartaCredito.Id != null) {
            Resgate__c resgate = criarResgate(cartaCredito);
            criarResgateDeCredito(cartaCredito, resgate, linha, assinatura.SBQQ__QuoteLine__r.SBQQ__ListPrice__c);
        }
    }

    // *Alteramos o valor do campo SBQQ__PreserveBundleStructureUponRenewals__c para permitir realizar a atualização da Assinatura
    private void permitirAlterarEstruturaDePacote(Contract contrato){
        contrato.SBQQ__PreserveBundleStructureUponRenewals__c = false;
        contractRepo.atualizar(contrato);
    }

    private Boolean temValorDeMulta(){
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

/*
        parametrosEntradaParcelaSAP.conta = conta;
        parametrosEntradaParcelaSAP.contrato = contrato;
        parametrosEntradaParcelaSAP.log = this.log;
        parametrosEntradaParcelaSAP.token = this.token;
        parametrosEntradaParcelaSAP.totalMultas = this.parametros.multa();
        parametrosEntradaParcelaSAP.produtoMulta = this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_MULTA);
        parametrosEntradaParcelaSAP.assinatura = assinatura;
        parametrosEntradaParcelaSAP.categoriaSAP = assinatura.SBQQ__Product__r.Categoria_SAP__c;
        new GerarParcelaSAPUseCase(parametrosEntradaParcelaSAP).iniciarCriarParcelasParaReducaoECancelamento(linhaMulta);*/
    }

    private void consultarEAtualizarAssinaturaNoSAP(SBQQ__Subscription__c assinatura, Contract contrato) {
        AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(contrato.Id_Assinatura_SAP__c);
        AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
        subscriptionStatus.Status = 'asOnHold';
        this.assinaturaSAPCallout.atualizar(contrato.Id_Assinatura_SAP__c, subscriptionStatus);

        AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
        List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();

        for(AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()){
            if(item.ItemNo == assinatura.SBQQ__Product__r.IdSAP__c){
                listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(this.parametros.novaQuantidadeDiarias(), item.UnitPrice, item.U_PriceBefDi, item));
            }
            else if(item.ItemNo == this.productRepo.obterPorProductCode(ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADMINITRATIVO).IdSAP__c){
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

        assinatura.SBQQ__Quantity__c = this.parametros.novaQuantidadeDiarias();
        assinatura.Multa__c = this.parametros.multa();
        assinatura.DiariasNaoUtilizadas__c = diariasNaoUtilizadas();
        if(assinatura.SBQQ__SubscriptionType__c == SubscriptionPickListsValues.Renewable){
            assinatura.SBQQ__RenewalQuantity__c -= this.parametros.diariasAlteradas;
        }
        else {
            SBQQ__Subscription__c assinaturaRenovavel = obterAssinaturaRenovavelDo(assinatura.SBQQ__Contract__c);
            if(assinaturaRenovavel == null){
                throw new GenericException(ASSINATURA_RENOVAVEL_NAO_ENCONTRADA);
            }
            assinaturaRenovavel.SBQQ__RenewalQuantity__c -= this.parametros.diariasAlteradas;
            assinaturasAtualizar.add(assinaturaRenovavel);
        }
        assinatura.SBQQ__ListPrice__c = preco;
        assinatura.SBQQ__NetPrice__c = calcularPrecoLiquido(preco);
        assinatura.SBQQ__SpecialPrice__c = preco;
        assinatura.SBQQ__RegularPrice__c = preco;
        assinatura.SBQQ__CustomerPrice__c = assinatura.SBQQ__NetPrice__c;
        assinatura.SBQQ__QuoteLine__c = linha.id;
        assinatura.UnitPrice_SAP__c = calcularUnitPriceSAP(assinatura, valorTotalLiquidoDaAssinaturaAntesDaAlteracao);
        assinaturasAtualizar.add(assinatura);
        subscriptionRepo.atualizar(assinaturasAtualizar);
    }

    private Decimal calcularPrecoLiquido(Decimal preco) {
        return preco - (this.parametros.credito / this.parametros.novaQuantidadeDiarias());
    }

    private Decimal calcularUnitPriceSAP(SBQQ__Subscription__c assinatura, Decimal valorTotalLiquidoDaAssinaturaAntesDaAlteracao) {
        return (valorTotalLiquidoDaAssinaturaAntesDaAlteracao - (assinatura.SBQQ__NetPrice__c * assinatura.SBQQ__Quantity__c)).setScale(2);
    }

    private SBQQ__Subscription__c obterAssinaturaRenovavelDo(Id contratoId){
        List<SBQQ__Subscription__c> assinaturas = this.subscriptionRepo.obterDoContratoFilho(contratoId);
        SBQQ__Subscription__c assinaturaRenovavel;

        for(SBQQ__Subscription__c assinatura : assinaturas) {
            if(assinatura.SBQQ__SubscriptionType__c == SubscriptionPickListsValues.Renewable){
                assinaturaRenovavel = assinatura;
                break;
            }
        }
        return assinaturaRenovavel;
    }

    private void cancelarAssets() {
        List<String> assetStatus = new List<String>{AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL};
        List<Asset> assets = this.assetRepo.obterPor(this.parametros.assinaturaId, assetStatus, parametros.diariasAlteradas);

        for(Asset asset : assets) {
            asset.Status = AssetPickListsValues.CANCELADO_POR_REDUCAO;
        }

        this.assetRepo.atualizar(assets);
    }

    private Carta_de_Credito__c criarCartaDeCredito(Case caso, Decimal precoDeListaProduto){
        CartaDeCreditoFactory.ParametrosCartaDeCredito parametrosCartaDeCreditoReducao = new CartaDeCreditoFactory.ParametrosCartaDeCredito();
        parametrosCartaDeCreditoReducao.caso = caso;
        parametrosCartaDeCreditoReducao.credito = this.parametros.credito;
        parametrosCartaDeCreditoReducao.precoDeListaProduto = precoDeListaProduto;
        parametrosCartaDeCreditoReducao.novaQntdContratada = this.parametros.novaQuantidadeDiarias();
        parametrosCartaDeCreditoReducao.ciclosRestantes = this.parametros.ciclosRestantes();

        Carta_de_Credito__c carta = new CartaDeCreditoFactory().criarCartaDeCreditoParaReducaoComValorReconcileAmountCalculado(parametrosCartaDeCreditoReducao);

        if(carta.Valor_inicial__c != null && carta.Valor_inicial__c >0) {
            cartaRepo.cadastrar(carta);
        }
        return carta;
    }

    private Resgate__c criarResgate(Carta_de_Credito__c cartaCredito) {
        Resgate__c resgate = new ResgateFactory().criarResgate(cartaCredito);
        resgateRepo.cadastrar(resgate);
        return resgate;
    }

    private void criarResgateDeCredito(Carta_de_Credito__c cartaCredito, Resgate__c resgate, SBQQ__QuoteLine__c linhaCotacao, Decimal precoDeListaProduto) {
        ResgateDeCreditoFactory.ParametrosResgateCredito parametrosResgateCredito = new ResgateDeCreditoFactory.ParametrosResgateCredito();
        parametrosResgateCredito.cartaCredito = cartaCredito;
        parametrosResgateCredito.resgate = resgate;
        parametrosResgateCredito.precoDeListaProduto = precoDeListaProduto;
        parametrosResgateCredito.novaQntdContratada = (Integer)linhaCotacao.SBQQ__Quantity__c;
        parametrosResgateCredito.cicloAtual = this.parametros.cicloAtual;
        parametrosResgateCredito.totalCiclos = this.parametros.totalCiclos;

        Resgate_de_Credito__c resgateCredito = new ResgateDeCreditoFactory().criarResgateDeCredito(parametrosResgateCredito);
        resgateCreditoRepo.cadastrar(resgateCredito);
    }

    private SBQQ__QuoteLine__c criarCotacao(SBQQ__Subscription__c assinatura, SBQQ__QuoteLine__c linhaMulta) {
        SBQQ__Quote__c cotacao = new SBQQ__Quote__c();
        cotacao.SBQQ__PricebookId__c = this.pricebookRepo.obterPricebookPadrao().Id;
        cotacao.SBQQ__Account__c = assinatura.SBQQ__Account__c;
        cotacao.SBQQ__StartDate__c = Date.today();
        cotacao.SBQQ__SubscriptionTerm__c = this.parametros.ciclosRestantes();
        cotacao.SBQQ__Type__c = REDUCAO;
        cotacao.SBQQ__Status__c = QuotePickListsValues.APROVADA;
        quoteRepo.cadastrar(cotacao);

        SBQQ__QuoteLine__c linha = new SBQQ__QuoteLine__c();
        linha.SBQQ__PricebookEntryId__c = assinatura.SBQQ__QuoteLine__r.SBQQ__PricebookEntryId__c;
        linha.SBQQ__Quote__c = cotacao.Id;
        linha.SBQQ__Product__c = assinatura.SBQQ__ProductId__c;
        linha.SBQQ__DefaultSubscriptionTerm__c = this.parametros.ciclosRestantes();
        linha.IdVindiItemAssinatura__c = assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        linha.SBQQ__Number__c = 1;
        linha.SBQQ__Quantity__c = this.parametros.novaQuantidadeDiarias();
        linha.SBQQ__AdditionalDiscountAmount__c = this.parametros.credito / this.parametros.novaQuantidadeDiarias();
        quoteLineRepo.cadastrar(linha);

        linhaMulta.SBQQ__NetPrice__c = this.parametros.multa();
        linhaMulta.SBQQ__Quote__c = cotacao.Id;
        linhaMulta.SBQQ__DefaultSubscriptionTerm__c = this.parametros.ciclosRestantes();
        linhaMulta.SBQQ__Quantity__c = 1;
        linhaMulta.SBQQ__Number__c = 2;

        quoteLineRepo.cadastrar(linhaMulta);

        return linha;
    }

    private Integer diariasNaoUtilizadas() {
        List<String> assetStatus = new List<String>{AssetPickListsValues.DISPONIVEL, AssetPickListsValues.INDISPONIVEL};
        List<Asset> assets = this.assetRepo.obterPor(this.parametros.assinaturaId, assetStatus, parametros.diariasContratadas);
        return assets.size() - this.parametros.diariasAlteradas;
    }

    private void realizarOperacoesVindi(SBQQ__Subscription__c assinatura) {
        atualizarQuantidadeDeProdutos(assinatura);
        inserirProdutoMultaNaAssinatura(assinatura);
        inserirDescontoDeCredito(assinatura);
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

    private void inserirDescontoDeCredito(SBQQ__Subscription__c assinatura) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = integer.valueOf(assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
        desconto.discount_type = 'amount';
        desconto.amount = this.parametros.calcularValorDesconto(assinatura);
        desconto.cycles = this.parametros.ciclosRestantes();

        if(desconto.amount > 0) {
            this.descontoAssinaturaVindiCallOut.adicionarDescontoNaAssinatura(desconto);
        }
    }

    public class ParametroProcesso {
        public String assinaturaId {get; set;}
        public Integer diariasContratadas {get; set;}
        public Integer diariasAlteradas {get; set;}
        public Decimal multaNaoCompensatoria;
        public Decimal multaPermanenciaMinima;
        public Decimal credito;
        public Integer totalCiclos;
        public Integer cicloAtual;
        public Decimal novoValorTotal;
        public Decimal novaMensalidade;
        public String casoId;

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
            return this.multa()/this.ciclosRestantes();
        }

        public Decimal calcularValorDesconto(SBQQ__Subscription__c assinatura) {
            if((assinatura.SBQQ__QuoteLine__r.SBQQ__ListPrice__c/12) * (novaQuantidadeDiarias()) > (credito/ciclosRestantes())) {
                return credito/ciclosRestantes();
            }else{
                return (assinatura.SBQQ__QuoteLine__r.SBQQ__ListPrice__c/12) * novaQuantidadeDiarias();
            }
        }
    }
}