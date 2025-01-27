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

    SBQQ__Subscription__c assinaturaAtual;
    SBQQ__QuoteLine__c quoteLineDowngrade;
    Item_de_manutencao__c itemDeManutencaoMulta;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoAtual;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoNovo;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMulta;

    Log log;

    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallOut;
    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;

    public DowngradeAssinaturaVindiUseCase(SBQQ__Subscription__c assinaturaAtual, 
                                            SBQQ__QuoteLine__c quoteLineDowngrade, 
                                            Item_de_manutencao__c itemDeManutencaoMulta, 
                                            Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoAtual, 
                                            Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoNovo, 
                                            Item_de_manutencao__c itemDeManutencaoAbatimentoMulta,
                                            Log log) {
        this.log = log;
        this.produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(this.log);
        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);

        this.assinaturaAtual = assinaturaAtual;
        this.quoteLineDowngrade = quoteLineDowngrade;
        this.itemDeManutencaoMulta = itemDeManutencaoMulta;
        this.itemDeManutencaoAbatimentoMensalProdutoAtual = itemDeManutencaoAbatimentoMensalProdutoAtual;
        this.itemDeManutencaoAbatimentoMensalProdutoNovo = itemDeManutencaoAbatimentoMensalProdutoNovo;
        this.itemDeManutencaoAbatimentoMulta = itemDeManutencaoAbatimentoMulta;
    }

    public void executar() {
        try {
            atualizarQuantidadeDoProdutoAtualCallOut();

            String productItemIdDowngrade = inserirProdutoDowngradeCallOut();
            this.quoteLineDowngrade.IdVindiItemAssinatura__c = productItemIdDowngrade;

            if (this.itemDeManutencaoMulta != null) {
                String productItemIdMulta = inserirProdutoMultaCallOut();
                this.itemDeManutencaoMulta.IdVindi__c = productItemIdMulta;
            }

            aplicarDescontoNosProdutosVindi();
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
        Decimal valorMensal = this.quoteLineDowngrade.SBQQ__NetPrice__c * this.quoteLineDowngrade.SBQQ__Quantity__c / this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c;
        pricingSchema.price = valorMensal / this.quoteLineDowngrade.SBQQ__Quantity__c;
        pricingSchema.schema_type = POR_UNIDADE;

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.product_id = Integer.valueOf(this.quoteLineDowngrade.SBQQ__Product__r.IdVindi__c);
        productItem.subscription_id = Integer.valueOf(this.assinaturaAtual.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        productItem.cycles = Integer.valueOf(this.quoteLineDowngrade.SBQQ__DefaultSubscriptionTerm__c);
        productItem.quantity = Integer.valueOf(this.quoteLineDowngrade.SBQQ__Quantity__c);
        productItem.status = ATIVO;
        productItem.pricing_schema = pricingSchema;

        return this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem).product_item.id;
    }

    private String inserirProdutoMultaCallOut() {
        Product2 produtoMulta = new ProductRepository().obterPorProductCode('MULTA');

        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = this.itemDeManutencaoMulta.Valor__c;
        pricingSchema.schema_type = POR_UNIDADE;

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.id = null;
        productItem.subscription_id = Integer.valueOf(this.assinaturaAtual.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        productItem.cycles = Integer.valueOf(this.itemDeManutencaoMulta.CiclosTotais__c);
        productItem.quantity = 1;
        productItem.product_id = Integer.valueOf(produtoMulta.IdVindi__c);
        productItem.status = ATIVO;
        productItem.pricing_schema = pricingSchema;

        return this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem).product_item.id;
    }

    private void aplicarDescontoNosProdutosVindi() {
        DescontoAssinaturaVindiCallout.DiscountResponse response;

        if (this.itemDeManutencaoAbatimentoMensalProdutoAtual != null) {
            response = aplicarDescontoVindi(this.assinaturaAtual.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, this.itemDeManutencaoAbatimentoMensalProdutoAtual.Valor__c.setScale(2, RoundingMode.DOWN), this.itemDeManutencaoAbatimentoMensalProdutoAtual.CiclosTotais__c.intValue());
            this.itemDeManutencaoAbatimentoMensalProdutoAtual.IdVindi__c = response?.discount?.id;
        }

        if (this.itemDeManutencaoAbatimentoMensalProdutoNovo != null) {
            response = aplicarDescontoVindi(this.quoteLineDowngrade.IdVindiItemAssinatura__c, this.itemDeManutencaoAbatimentoMensalProdutoNovo.Valor__c.setScale(2, RoundingMode.DOWN), this.itemDeManutencaoAbatimentoMensalProdutoNovo.CiclosTotais__c.intValue());
            this.itemDeManutencaoAbatimentoMensalProdutoNovo.IdVindi__c = response?.discount?.id;
        }

        if (this.itemDeManutencaoAbatimentoMulta != null) {
            response = aplicarDescontoVindi(this.itemDeManutencaoMulta.IdVindi__c, this.itemDeManutencaoAbatimentoMulta.Valor__c.setScale(2, RoundingMode.DOWN), this.itemDeManutencaoAbatimentoMulta.CiclosTotais__c.intValue());
            this.itemDeManutencaoAbatimentoMulta.IdVindi__c = response?.discount?.id;
        }
    }

    private DescontoAssinaturaVindiCallout.DiscountResponse aplicarDescontoVindi(String productItemId, Decimal valorDesconto, Integer ciclos) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
        desconto.product_item_id = Integer.valueOf(productItemId);
        desconto.discount_type = 'amount';
        desconto.amount = valorDesconto;
        desconto.cycles = ciclos;
        return this.descontoAssinaturaVindiCallOut.adicionarDescontoNaAssinatura(desconto);
    }
}