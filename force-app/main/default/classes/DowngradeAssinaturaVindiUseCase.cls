/**
 * UseCase chamada no downgrade de assinatura (AprovarCotacaoDowngradeUseCase) para realizar as operações na Vindi. 
 * Essa UseCase NÃO tem responsabilidade de persistir dados nos objetos do SF. 
 * Autor: Leonardo Barão
 * Data: 01/04/2024
 */
public class DowngradeAssinaturaVindiUseCase {
    public static final String ATIVO = 'active';
    public static final String POR_UNIDADE = 'per_unit';
    public static final String VALOR = 'amount';

    ParametrosProcesso parametros;
    SBQQ__Subscription__c assinaturaAtual;
    SBQQ__QuoteLine__c quoteLineDowngrade;
    SBQQ__QuoteLine__c quoteLineMulta;
    Case casoDowngrade;
    Log log;

    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallOut;
    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;

    public DowngradeAssinaturaVindiUseCase(SBQQ__Subscription__c assinaturaAtual, SBQQ__QuoteLine__c quoteLineDowngrade, 
                                            SBQQ__QuoteLine__c quoteLineMulta, Case casoDowngrade, Log log) {
        this.log = log;
        this.produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(this.log);
        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);
        this.parametros = parametros;
        this.assinaturaAtual = assinaturaAtual;
        this.quoteLineDowngrade = quoteLineDowngrade;
        this.quoteLineMulta = quoteLineMulta;
        this.casoDowngrade = casoDowngrade;
        this.parametros = new ParametrosProcesso(this.casoDowngrade, this.quoteLineDowngrade);
    }

    public void executar() {
        try {
            atualizarQuantidadeDoProdutoAtualCallOut();

            String productItemIdDowngrade = inserirProdutoDowngradeCallOut();
            this.quoteLineDowngrade.IdVindiItemAssinatura__c = productItemIdDowngrade;

            if (this.quoteLineMulta != null) {
                String productItemIdMulta = inserirProdutoMultaCallOut();
                this.quoteLineMulta.IdVindiItemAssinatura__c = productItemIdMulta;
                this.assinaturaAtual.Id_Multa_Vindi__c = productItemIdMulta;
            }

            inserirDescontoDeCreditoCallOut(productItemIdDowngrade);
        } catch (Exception ex) {
            System.debug('Exception DowngradeAssinaturaVindiUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void atualizarQuantidadeDoProdutoAtualCallOut() {
        ProdutoAssinaturaVindiCallout.ProductItemBase productItem = new ProdutoAssinaturaVindiCallout.ProductItemBase();
        productItem.id = this.assinaturaAtual.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        productItem.status = ATIVO;

        if (this.assinaturaAtual.SBQQ__Quantity__c > 0) {
            productItem.quantity = Integer.valueOf(this.assinaturaAtual.SBQQ__Quantity__c);
        } else {
            ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
            productItem.quantity = 1;
            pricingSchema.price = 0;
            productItem.pricing_schema = pricingSchema;
        }

        this.produtoAssinaturaVindiCallOut.atualizarQuantidadeProduto(productItem);
    }

    private String inserirProdutoDowngradeCallOut() {
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = (this.parametros.obterMensalidadePlanoDowngrade() / this.quoteLineDowngrade.SBQQ__Quantity__c);
        pricingSchema.schema_type = POR_UNIDADE;

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.product_id = Integer.valueOf(this.quoteLineDowngrade.SBQQ__Product__r.IdVindi__c);
        productItem.subscription_id = Integer.valueOf(this.quoteLineDowngrade.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        productItem.cycles = Integer.valueOf(this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c);
        productItem.quantity = Integer.valueOf(this.quoteLineDowngrade.SBQQ__Quantity__c);
        productItem.status = ATIVO;
        productItem.pricing_schema = pricingSchema;

        return this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem).product_item.id;
    }

    private String inserirProdutoMultaCallOut() {
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = this.parametros.parcelaMulta();
        pricingSchema.schema_type = POR_UNIDADE;

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.id = null;
        productItem.subscription_id = Integer.valueOf(this.quoteLineMulta.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        productItem.cycles = Integer.valueOf(this.quoteLineMulta.SBQQ__DefaultSubscriptionTerm__c);
        productItem.quantity = 1;
        productItem.product_id = Integer.valueOf(this.quoteLineMulta.SBQQ__Product__r.IdVindi__c);
        productItem.status = ATIVO;
        productItem.pricing_schema = pricingSchema;

        return this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem).product_item.id;
    }

    private void inserirDescontoDeCreditoCallOut(String productItemIdDowngrade) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = Integer.valueOf(productItemIdDowngrade);
        desconto.discount_type = VALOR;
        desconto.amount = this.parametros.calcularValorDesconto();
        desconto.cycles = Integer.valueOf(this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c);
        desconto.quantity = 1;

        this.descontoAssinaturaVindiCallOut.adicionarDescontoNaAssinatura(desconto);
    }

    public class ParametrosProcesso {
        public Case casoDowngrade;
        public SBQQ__QuoteLine__c quoteLineDowngrade;

        public ParametrosProcesso(Case casoDowngrade, SBQQ__QuoteLine__c quoteLineDowngrade) {
            this.casoDowngrade = casoDowngrade;
            this.quoteLineDowngrade = quoteLineDowngrade;
        }

        private Decimal obterMensalidadePlanoDowngrade() {
            return this.quoteLineDowngrade.SBQQ__ListPrice__c * this.casoDowngrade.DiariasAlteradas__c / this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c;
        }

        private Decimal obterCredito() {
            return this.casoDowngrade.Credito__c;
        }

        private Decimal totalMulta() {
            Decimal multaPermanenciaMinima = this.casoDowngrade.Multa_por_permanencia_minima__c ?? 0;
            Decimal multaNaoCompensatoria = this.casoDowngrade.Multa_nao_compensatoria__c ?? 0;
            return multaNaoCompensatoria + multaPermanenciaMinima;
        }

        private Decimal parcelaMulta() {
            return ((totalMulta()) / ciclosRestantes());
        }

        private Decimal ciclosRestantes() {
            return this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c;
        }

        private Decimal calcularValorDesconto() {
            if ((this.quoteLineDowngrade.SBQQ__ListPrice__c / ciclosRestantes()) * (this.quoteLineDowngrade.SBQQ__Quantity__c) > (obterCredito() / ciclosRestantes())) {
                return obterCredito() / ciclosRestantes();
            }
                
            return (this.quoteLineDowngrade.SBQQ__ListPrice__c * this.quoteLineDowngrade.SBQQ__Quantity__c) / ciclosRestantes();
        }
    }
}