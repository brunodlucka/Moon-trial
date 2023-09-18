/**
 * @Author: Gabriel Oliveira
 * @Descrição: Integração com API de Product Items da Vindi
 * @Data: 20/12/2021
 */

public class ProdutoAssinaturaVindiCallout extends BaseCallOut
    implements
        CalculadoraAntecipacaoDeParcelasUseCase.ObterItensDeProdutoPorAssinaturaCallout, 
        QuantMaxAntecipacaoParcelasUseCase.ObterItensDeProdutoPorAssinaturaCallout {

    Log log;

    public ProdutoAssinaturaVindiCallout(Log log) {
        this.log = log;
    }

    public ProdutoAssinaturaVindiCallout() {
        this.log = new log();
    }

    public ProductItemResponse obterPorItemDaAssinatura(String idItemAssinatura) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaItemAssinaturaVindi')
            .addPath('/' + idItemAssinatura)
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        return ((ProductItemResponse)JSON.deserialize(response.getBody(), ProductItemResponse.class));
    }

    public ProductItemResponse atualizarQuantidadeProduto(ProductItemBase productItem) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
          .setCustomSettings('AtualizarProdutoNaAssinaturaVindi')
          .addPath('/' + productItem.id)
          .setBody((JSON.serialize(productItem)))
          .send();

          ProductItemResponse produtoResponse = ((ProductItemResponse)JSON.deserialize(response.getBody(), ProductItemResponse.class));

          this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
          return produtoResponse;
    }

    public ProductItemResponse adicionarProdutoNaAssinatura(ProductItem productItem) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
          .setCustomSettings('AdicionarProdutoNaAssinaturaVindi')
          .setBody((JSON.serialize(productItem)))
          .send();
        
          ProductItemResponse produtoResponse = ((ProductItemResponse)JSON.deserialize(response.getBody(), ProductItemResponse.class));

          this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
          return produtoResponse;
    }

    public ProductItemResponse deletarProdutosNaAssinatura(String idVindi){
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
          .setCustomSettings('DeletarProdutosNaAssinaturaVindi')
          .addPath('/'+idVindi)
          .send();

        ProductItemResponse produtoResponse = ((ProductItemResponse)JSON.deserialize(response.getBody(), ProductItemResponse.class));
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return produtoResponse;
    }

    public ProductItemResponse inativarProdutoNaAssinatura(String idVindi) {
        Map<String, String> body = new Map<String, String>();
        body.put('status', 'inactive');

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
          .setCustomSettings('InativarProdutoNaAssinaturaVindi')
          .setBody(JSON.serialize(body))
          .addPath('/'+idVindi)
          .send();

        ProductItemResponse produtoResponse = ((ProductItemResponse) JSON.deserialize(response.getBody(), ProductItemResponse.class));
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return produtoResponse;
    }

    public ProductItemsResponse obterPorAssinatura(String assinaturaVindiId) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
          .setCustomSettings('ConsultaItensAssinaturaVindi')
          .addPath('/'+ assinaturaVindiId)
          .addPath('/product_items')
          .send();

        ProductItemsResponse produtoResponse = ((ProductItemsResponse)JSON.deserialize(response.getBody(), ProductItemsResponse.class));
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return produtoResponse;
    }

    public void salvarLogs(Id contaId) {
        if(contaId != null){
            this.log.setContaId(contaId);
        }

        this.log.salvar();
    }

    public void salvarLogs(SBQQ__Quote__c quote) {
        if(quote != null){
            this.log.setCotacao(quote.Id);
        }

        this.log.salvar();
    }

    public virtual class ProductItemBase {
        public String id { get; set; }
        public Integer quantity { get; set; }
        public String status { get; set; }
        public PricingSchema pricing_schema { get; set; }
    }

    public class ProductItem extends ProductItemBase
        implements CalculadoraAntecipacaoDeParcelasUseCase.ItemDeProduto,
            QuantMaxAntecipacaoParcelasUseCase.ItemDeProduto {

        public Integer product_id { get; set; }
        public Integer subscription_id { get; set; }
        public Integer cycles { get; set; }
        public Integer uses { get; set; }
        public Product product { get; set; }
        public List<Discount> discounts { get; set; }   
        public PricingSchema pricing_schema { get; set; }

        public Integer obterQuantidadeDeParcelasRestantes () {
            return cycles - uses;
        }

        public Integer obterUsos () {
            return uses;
        }

        public Integer obterCiclos () {
            return cycles;
        }

        public Decimal obterValorDaParcela () {
            Integer quantidade = obterQuantidade();
            Decimal precoUnitario = obterValorUnitario();
            Decimal descontos = obterValorTotalDeDescontos();

            return quantidade * precoUnitario - descontos;
        }

        public Integer obterQuantidade () {
            return quantity;
        }

        public Decimal obterValorUnitario () {
            return pricing_schema.obterPreco();
        }

        public Decimal obterValorTotalDeDescontos () {
            Decimal valorTotalDeDescontos = 0.0;

            for (Discount desconto : discounts) {
                valorTotalDeDescontos += desconto.obterValor();
            }

            return valorTotalDeDescontos;
        }

        
        public ProductItem converterDa (SBQQ__QuoteLine__c quoteLine, String assinaturaVindiId) {

            PricingSchema preco = new PricingSchema();
            Discount desconto = new Discount();
            List<Discount> listaDeDescontos = new List<Discount>();

            verificarTermoDaAssinaturaPadrao(quoteLine);
            cycles = (Integer)quoteLine.SBQQ__DefaultSubscriptionTerm__c;
            quantity = (Integer)quoteLine.SBQQ__Quantity__c;
            product_id = Integer.valueOf(quoteLine.SBQQ__Product__r.IdVindi__c);
            subscription_id = Integer.valueOf(assinaturaVindiId);

            //Campos do Pricing Schema:
            preco.price = calcularPrecoDoProduto(quoteLine);
            preco.schema_type = 'per_unit'; 
            pricing_schema = preco;

            //Campos do desconto:
            if(quoteLine.SBQQ__TotalDiscountAmount__c !=null) {
              desconto.amount = calcularDesconto(quoteLine);
              desconto.cycles = (Integer) quoteLine.SBQQ__DefaultSubscriptionTerm__c ;
              desconto.discount_type ='amount';
              listaDeDescontos.add(desconto);

              if(desconto.amount > 0)
                discounts = listaDeDescontos;
            }

          return  this;
        }

        public void verificarTermoDaAssinaturaPadrao(SBQQ__QuoteLine__c quoteLine) {
            if(quoteLine.SBQQ__DefaultSubscriptionTerm__c == null) {
                quoteLine.SBQQ__DefaultSubscriptionTerm__c = 1;
            }
        }

        public Decimal calcularPrecoDoProduto(SBQQ__QuoteLine__c quoteLine) {
            Decimal calcularPreco = (Decimal) (quoteLine.SBQQ__ListPrice__c / quoteLine.SBQQ__DefaultSubscriptionTerm__c);

            return calcularPreco.setScale(2);
        }

        public Decimal calcularDesconto(SBQQ__QuoteLine__c quoteLine) {
            Decimal calcularDesconto = (Decimal) quoteLine.SBQQ__TotalDiscountAmount__c / quoteLine.SBQQ__DefaultSubscriptionTerm__c;

            return calcularDesconto.setScale(2);
        }
    }

    public class PricingSchema {
        public Decimal price { get; set; }
        public String schema_type { get; set; }

        private Decimal obterPreco () {
            return price;
        }
    }

    public class ProductItemResponse {
        public ProductItem product_item {get; set;}

        public Boolean integrouComSucesso() {
            return product_item != null;
        }

        public ProductItem obterItemDoProduto () {
            return product_item;
        }
    }

    public class ProductItemsResponse
        implements CalculadoraAntecipacaoDeParcelasUseCase.ObterItensDeProdutoPorAssinaturaResponse,
            QuantMaxAntecipacaoParcelasUseCase.ObterItensDeProdutoPorAssinaturaResponse {

        public List<ProductItem> product_items {get; set;}

        public List<ProductItem> obterItensDeProduto() {
            return product_items;
        }
    }

    public class Discount {
        public String discount_type { get; set; }
        public Decimal amount { get; set; }
        public Integer cycles { get; set; }

        public Decimal obterValor () {
            return amount;
        }
    }

    public class Product {
        public String name { get; set; }
    }
}