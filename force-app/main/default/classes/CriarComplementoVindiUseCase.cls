/**
 * UseCase utilizada para criar o item de complemento de reserva na Vindi. [7578]
 * Essa UseCase realiza a integração com a Vindi e armazena o Id do product item no campo IdVindiComplemento__c do Resgate__c.
 * Autor: Leonardo Barão
 * Data: 09/09/2024
 */
public class CriarComplementoVindiUseCase {

    @future(callout=true) 
    public static void executarAsync(Id resgateId) {
        new CriarComplementoVindi(resgateId).executar();
    }

    public class CriarComplementoVindi {
        Resgate__c resgate;
        Log log;
        ProductRepository productRepo;
        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallOut;

        public CriarComplementoVindi(Id resgateId) {
            this.resgate = new ResgateRepository().obterPorId(resgateId);
            this.log = new Log();
            this.productRepo = new ProductRepository();
            this.produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(this.log);
        }

        public void executar() {
            try {
                if (this.resgate.QuantidadeParcelasComplemento__c != null && this.resgate.QuantidadeParcelasComplemento__c > 0) {
                    Decimal valorUnidade = (this.resgate.ValorComplemento__c / this.resgate.QuantidadeParcelasComplemento__c).setScale(2, RoundingMode.DOWN);
    
                    ProdutoAssinaturaVindiCallout.PricingSchema pricingSchema = new ProdutoAssinaturaVindiCallout.PricingSchema();
                    pricingSchema.price = valorUnidade;
                    pricingSchema.schema_type = 'per_unit';
            
                    ProdutoAssinaturaVindiCallout.ProductItem productItem = new ProdutoAssinaturaVindiCallout.ProductItem();
                    productItem.product_id = Integer.valueOf(this.productRepo.obterPorProductCode('COMPLEMENTO_RESERVA')?.IdVindi__c);
                    productItem.subscription_id = Integer.valueOf(this.resgate.Conta__r.Id_Assinatura_Vindi__c);
                    productItem.cycles = this.resgate.QuantidadeParcelasComplemento__c.intValue();
                    productItem.quantity = 1;
                    productItem.status = 'active';
                    productItem.pricing_schema = pricingSchema;
            
                    String productItemIdComplemento = this.produtoAssinaturaVindiCallOut.adicionarProdutoNaAssinatura(productItem).product_item.id;
                    if (String.isNotEmpty(productItemIdComplemento)) {
                        Resgate__c reserva = new Resgate__c(
                            Id = this.resgate.Id,
                            IdVindiComplemento__c = productItemIdComplemento
                        );
                        update reserva;
                    }
                }
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.resgate.Conta__c);
                this.log.setResgateId(this.resgate.Id);
                this.log.salvar();
            }
        }
    }
}