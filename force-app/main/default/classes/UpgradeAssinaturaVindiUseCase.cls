public class UpgradeAssinaturaVindiUseCase {
    public static final String ATIVO = 'active';
    public static final String POR_UNIDADE = 'per_unit';
    public static final String VALOR = 'amount';

    Log log;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallOut;
    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;
    SubscriptionRepository subscriptionRepo;
    QuoteLineRepository quoteLineRepo;
    QuoteRepository quoteRepository;
    AccountRepository accountRepository;
    ContractRepository contractRepo;
    TokenSAP token;
    ParametrosProcesso parametros;

    public UpgradeAssinaturaVindiUseCase(ParametrosProcesso parametros, Log log) {
        this.log = log;
        this.produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(this.log);
        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);
        this.subscriptionRepo = new SubscriptionRepository();
        this.quoteLineRepo = new QuoteLineRepository();
        this.contractRepo = new ContractRepository();
        this.accountRepository = new AccountRepository();
        this.quoteRepository = new QuoteRepository();
        this.token = new TokenSAP(this.log);
        this.parametros = parametros;
    }

    public void iniciar() {
        SBQQ__Subscription__c assinaturaAntiga = subscriptionRepo.obterPorId(this.parametros.assinaturaId);
        System.debug(assinaturaAntiga);
        System.debug(this.parametros.linhaNovaCotacao);
        atualizarQuantidadeDoProdutoAtualCallout(assinaturaAntiga, this.parametros.linhaNovaCotacao);

        String idAssinaturaVindi = parametros.linhaNovaCotacao.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c;

        ProdutoAssinaturaVindiCallout.ProductItemResponse itemResponse = inserirProdutoUpgradeCallout(parametros.linhaNovaCotacao, idAssinaturaVindi, this.parametros.mensalidadePlanoUpgrade);

        inserirDescontoDeCreditoCallout(parametros.linhaNovaCotacao, itemResponse.product_item);

        SBQQ__Subscription__c assinaturaUpgrade = subscriptionRepo.obterPorId(this.parametros.assinaturaId);
        Contract contrato = contractRepo.obterPor(assinaturaUpgrade.SBQQ__Contract__c);
        Account conta = this.accountRepository.obterPorId(this.parametros.linhaNovaCotacao.SBQQ__Quote__r.SBQQ__Account__c);

        SBQQ__QuoteLine__c linhaCotacaoUpgrade = this.quoteLineRepo.obterPorId(this.parametros.linhaNovaCotacao.Id);
        List<SBQQ__QuoteLine__c> linhasCotacaoUpgrade = new List<SBQQ__QuoteLine__c>{linhaCotacaoUpgrade};

        new GerarParcelaSAPUseCase(conta, linhasCotacaoUpgrade, contrato, log, token).iniciar(); 

        this.descontoAssinaturaVindiCallOut.salvarLogs(parametros.linhaNovaCotacao.SBQQ__Quote__r.SBQQ__Account__c);

        vincularProductItemIdNaLinhaCotacao(itemResponse, linhaCotacaoUpgrade);

    }

    private void vincularProductItemIdNaLinhaCotacao(ProdutoAssinaturaVindiCallout.ProductItemResponse itemResponse, SBQQ__QuoteLine__c linhaCotacaoUpgrade){

        //SBQQ__QuoteLine__c quoteLineItem = new SBQQ__QuoteLine__c();
        //quoteLineItem.Id = parametros.linhaNovaCotacao.Id;
        linhaCotacaoUpgrade.IdVindiItemAssinatura__c = itemResponse.product_item.id;
        quoteLineRepo.atualizar(linhaCotacaoUpgrade);

    }

    private void atualizarQuantidadeDoProdutoAtualCallout(SBQQ__Subscription__c assinaturaAntiga, SBQQ__QuoteLine__c quoteLineAtual) {
        ProdutoAssinaturaVindiCallout.ProductItemBase productItem = new ProdutoAssinaturaVindiCallout.ProductItemBase();
        System.debug('Id Vindi do Item da Assinatura salvo na Linha de Cotação >>> ' + assinaturaAntiga.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
        productItem.id = assinaturaAntiga.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        productItem.status = ATIVO;
        system.debug(assinaturaAntiga.SBQQ__Quantity__c);
        system.debug(quoteLineAtual.SBQQ__Quantity__c);
        if (assinaturaAntiga.SBQQ__Quantity__c - quoteLineAtual.SBQQ__Quantity__c > 0) {
            productItem.quantity = Integer.valueof(assinaturaAntiga.SBQQ__Quantity__c - quoteLineAtual.SBQQ__Quantity__c);
        } else {
            productItem.quantity = 1;
            productItem.pricing_schema = new ProdutoAssinaturaVindiCallout.PricingSchema();
            productItem.pricing_schema.price = 0;
        }

        this.produtoAssinaturaVindiCallOut.atualizarQuantidadeProduto(productItem);
    }

    private ProdutoAssinaturaVindiCallout.ProductItemResponse inserirProdutoUpgradeCallout(SBQQ__QuoteLine__c linhaNovaCotacao, String idAssinaturaVindi, Decimal mensalidadePlanoUpgrade) {
        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = (mensalidadePlanoUpgrade/linhaNovaCotacao.SBQQ__Quantity__c);
        pricingSchema.schema_type = POR_UNIDADE;
        productItem.product_id = Integer.valueof(linhaNovaCotacao.SBQQ__Product__r.IdVindi__c);
        productItem.subscription_id = Integer.valueof(idAssinaturaVindi);
        productItem.cycles = Integer.valueof(linhaNovaCotacao.SBQQ__DefaultSubscriptionTerm__c);
        productItem.quantity = Integer.valueof(linhaNovaCotacao.SBQQ__Quantity__c);
        productItem.pricing_schema = pricingSchema;
        productItem.status = ATIVO;

        return this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem);
    }

    private void inserirDescontoDeCreditoCallout(SBQQ__QuoteLine__c linhaNovaCotacao, ProdutoAssinaturaVindiCallout.ProductItem productItemUpgrade) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = Integer.valueof(productItemUpgrade.id);
        desconto.discount_type = VALOR;
        desconto.amount = this.parametros.calcularValor();
        desconto.cycles = Integer.valueof(linhaNovaCotacao.SBQQ__DefaultSubscriptionTerm__c);
        desconto.quantity = 1;

        this.descontoAssinaturaVindiCallOut.adicionarDescontoNaAssinatura(desconto);

    }

    public class ParametrosProcesso {
        public String assinaturaId;
        public SBQQ__QuoteLine__c linhaNovaCotacao;
        public Decimal mensalidadePlanoUpgrade;
        public Integer cicloAtual;
        public Integer totalCiclos;
        public Decimal credito;

        private Decimal ciclosRestantes() {
            return totalCiclos - cicloAtual;
        }

        private Decimal calcularValor() {
            if((linhaNovaCotacao.SBQQ__ListPrice__c/12) * (linhaNovaCotacao.SBQQ__Quantity__c) > (credito/ciclosRestantes())) {
                return credito/ciclosRestantes();
            }else{
                return (linhaNovaCotacao.SBQQ__ListPrice__c * linhaNovaCotacao.SBQQ__Quantity__c) / ciclosRestantes();
            }
        }
    }
}