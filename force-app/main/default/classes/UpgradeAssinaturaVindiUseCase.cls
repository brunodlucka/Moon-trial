/**
 * UseCase chamada no upgrade de assinatura (ConversaoOportunidadeTipoUpgradeUseCase) para realizar as operações na Vindi. 
 * Essa UseCase NÃO tem responsabilidade de persistir dados nos objetos do SF. 
 * Autor: Leonardo Barão
 * Data: 27/03/2024
 */
public class UpgradeAssinaturaVindiUseCase {
    public static final String ATIVO = 'active';
    public static final String POR_UNIDADE = 'per_unit';
    public static final String VALOR = 'amount';

    Log log;
    ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallOut;
    DescontoAssinaturaVindiCallout descontoAssinaturaVindiCallOut;
    
    SBQQ__Subscription__c assinaturaAntiga;
    SBQQ__QuoteLine__c linhaUpgrade;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoAtual;
    Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoNovo;

    public UpgradeAssinaturaVindiUseCase(SBQQ__Subscription__c assinaturaAntiga, SBQQ__QuoteLine__c linhaUpgrade, 
                                        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoAtual, 
                                        Item_de_manutencao__c itemDeManutencaoAbatimentoMensalProdutoNovo, Log log) {
        this.log = log;
        this.produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(this.log);
        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);
        this.assinaturaAntiga = assinaturaAntiga;
        this.linhaUpgrade = linhaUpgrade;
        this.itemDeManutencaoAbatimentoMensalProdutoAtual = itemDeManutencaoAbatimentoMensalProdutoAtual;
        this.itemDeManutencaoAbatimentoMensalProdutoNovo = itemDeManutencaoAbatimentoMensalProdutoNovo;
    }

    public void executar() {
        try {
            atualizarQuantidadeDoProdutoAtualCallout();
        
            String productItemIdGerado = inserirProdutoUpgradeCallout();
            this.linhaUpgrade.IdVindiItemAssinatura__c = productItemIdGerado;

            aplicarDescontoNosProdutosVindi();
        } catch (Exception ex) {
            System.debug('Exception UpgradeAssinaturaVindiUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void atualizarQuantidadeDoProdutoAtualCallout() {
        ProdutoAssinaturaVindiCallout.ProductItemBase productItem = new ProdutoAssinaturaVindiCallout.ProductItemBase();
        productItem.id = this.assinaturaAntiga.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        productItem.status = ATIVO;
        
        if (this.assinaturaAntiga.SBQQ__Quantity__c > 0) {
            productItem.quantity = this.assinaturaAntiga.SBQQ__Quantity__c.intValue();
        } else {
            productItem.quantity = 1;
            productItem.pricing_schema = new ProdutoAssinaturaVindiCallout.PricingSchema();
            productItem.pricing_schema.price = 0;
        }

        this.produtoAssinaturaVindiCallOut.atualizarQuantidadeProduto(productItem);
    }

    private String inserirProdutoUpgradeCallout() {
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        Decimal valorMensal = this.linhaUpgrade.SBQQ__NetPrice__c * this.linhaUpgrade.SBQQ__Quantity__c / this.linhaUpgrade.SBQQ__DefaultSubscriptionTerm__c;
        pricingSchema.price = valorMensal / this.linhaUpgrade.SBQQ__Quantity__c;
        pricingSchema.schema_type = POR_UNIDADE;

        ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
        productItem.product_id = Integer.valueof(this.linhaUpgrade.SBQQ__Product__r.IdVindi__c);
        productItem.subscription_id = Integer.valueof(this.linhaUpgrade.SBQQ__Quote__r.SBQQ__Account__r.Id_Assinatura_Vindi__c);
        productItem.cycles = Integer.valueof(this.linhaUpgrade.SBQQ__DefaultSubscriptionTerm__c);
        productItem.quantity = Integer.valueof(this.linhaUpgrade.SBQQ__Quantity__c);
        productItem.pricing_schema = pricingSchema;
        productItem.status = ATIVO;

        return this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem).product_item.id;
    }

    private void aplicarDescontoNosProdutosVindi() {
        DescontoAssinaturaVindiCallout.DiscountResponse response;

        if (this.itemDeManutencaoAbatimentoMensalProdutoAtual != null) {
            response = aplicarDescontoVindi(this.assinaturaAntiga.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, this.itemDeManutencaoAbatimentoMensalProdutoAtual.Valor__c.setScale(2, RoundingMode.DOWN), this.itemDeManutencaoAbatimentoMensalProdutoAtual.CiclosTotais__c.intValue());
            this.itemDeManutencaoAbatimentoMensalProdutoAtual.IdVindi__c = response?.discount?.id;
        }

        if (this.itemDeManutencaoAbatimentoMensalProdutoNovo != null) {
            response = aplicarDescontoVindi(this.linhaUpgrade.IdVindiItemAssinatura__c, this.itemDeManutencaoAbatimentoMensalProdutoNovo.Valor__c.setScale(2, RoundingMode.DOWN), this.itemDeManutencaoAbatimentoMensalProdutoNovo.CiclosTotais__c.intValue());
            this.itemDeManutencaoAbatimentoMensalProdutoNovo.IdVindi__c = response?.discount?.id;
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