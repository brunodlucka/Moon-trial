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
    
    ParametrosProcesso parametros;
    SBQQ__Subscription__c assinaturaAntiga;
    SBQQ__QuoteLine__c linhaUpgrade;

    public UpgradeAssinaturaVindiUseCase(ParametrosProcesso parametros, SBQQ__Subscription__c assinaturaAntiga, SBQQ__QuoteLine__c linhaUpgrade, Log log) {
        this.log = log;
        this.produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(this.log);
        this.descontoAssinaturaVindiCallOut = new DescontoAssinaturaVindiCallout(this.log);
        this.parametros = parametros;
        this.assinaturaAntiga = assinaturaAntiga;
        this.linhaUpgrade = linhaUpgrade;
    }

    public void executar() {
        try {
            atualizarQuantidadeDoProdutoAtualCallout();
        
            String productItemIdGerado = inserirProdutoUpgradeCallout();
            this.linhaUpgrade.IdVindiItemAssinatura__c = productItemIdGerado;

            if (this.parametros.credito > 0) {
                inserirDescontoDeCreditoCallout(productItemIdGerado);
            }
        } catch (Exception ex) {
            System.debug('Exception UpgradeAssinaturaVindiUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString());
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void atualizarQuantidadeDoProdutoAtualCallout() {
        ProdutoAssinaturaVindiCallout.ProductItemBase productItem = new ProdutoAssinaturaVindiCallout.ProductItemBase();
        productItem.id = this.assinaturaAntiga.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c;
        productItem.status = ATIVO;
        
        if (this.assinaturaAntiga.SBQQ__Quantity__c - this.linhaUpgrade.SBQQ__Quantity__c > 0) {
            productItem.quantity = Integer.valueof(this.assinaturaAntiga.SBQQ__Quantity__c - this.linhaUpgrade.SBQQ__Quantity__c);
        } else {
            productItem.quantity = 1;
            productItem.pricing_schema = new ProdutoAssinaturaVindiCallout.PricingSchema();
            productItem.pricing_schema.price = 0;
        }

        this.produtoAssinaturaVindiCallOut.atualizarQuantidadeProduto(productItem);
    }

    private String inserirProdutoUpgradeCallout() {
        ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
        pricingSchema.price = (this.parametros.mensalidadePlanoUpgrade / this.linhaUpgrade.SBQQ__Quantity__c);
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

    private void inserirDescontoDeCreditoCallout(String productItemId) {
        DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();

        desconto.product_item_id = Integer.valueOf(productItemId);
        desconto.discount_type = VALOR;
        desconto.amount = calcularValor();
        desconto.cycles = Integer.valueof(this.linhaUpgrade.SBQQ__DefaultSubscriptionTerm__c);
        desconto.quantity = 1;
        
        this.descontoAssinaturaVindiCallOut.adicionarDescontoNaAssinatura(desconto);
    }

    private Decimal calcularValor() {
        if ((this.linhaUpgrade.SBQQ__ListPrice__c * this.linhaUpgrade.SBQQ__Quantity__c) > this.parametros.credito) {
            return this.parametros.credito / this.parametros.ciclosRestantes();
        }

        return (this.linhaUpgrade.SBQQ__ListPrice__c * this.linhaUpgrade.SBQQ__Quantity__c) / this.parametros.ciclosRestantes();
    }

    public class ParametrosProcesso {
        public Decimal mensalidadePlanoUpgrade;
        public Integer cicloAtual;
        public Integer totalCiclos;
        public Decimal credito;

        private Decimal ciclosRestantes() {
            return totalCiclos - cicloAtual;
        }
    }
}