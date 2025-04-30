/**
 * @Author: Gabriel Oliveira
 * @Descrição: Integração com API de desconto da Vindi
 * @Data: 21/12/2021
 */

public class DescontoAssinaturaVindiCallout extends BaseCallOut {
    Log log;

    public DescontoAssinaturaVindiCallout(Log log) {
        this.log = log;
    }

    public DiscountResponse adicionarDescontoNaAssinatura(Discount desconto) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
          .setCustomSettings('AdicionarDescontoNaAssinaturaVindi')
          .setBody(JSON.serialize(desconto))
          .send();

        DiscountResponse descontoResponse = ((DiscountResponse)JSON.deserialize(response.getBody(), DiscountResponse.class));

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return descontoResponse;
    }

    public DiscountResponse obterDesconto(String descontoId){

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
          .setCustomSettings('ObterDescontoVindi')
          .addPath('/')
          .addPath(descontoId)
          .send();

        DiscountResponse descontoResponse = ((DiscountResponse)JSON.deserialize(response.getBody(), DiscountResponse.class));

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return descontoResponse;

    }

    // 13/01 - Gabriel Oliveira - ponto a ser refinado com o PO, não deletar pois será utilizado em US futura
    // public DiscountResponse removerDescontoNaAssinatura(String idDesconto) {

    //     HttpRestBuilder builder = new HttpRestBuilder();
    //     response = builder
    //       .setCustomSettings('DeletarDescontoNaAssinaturaVindi')
    //       .addPath(idDesconto)
    //       .send();

    //     DiscountResponse descontoResponse = ((DiscountResponse)JSON.deserialize(response.getBody(), DiscountResponse.class));

    //     this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
    //     return descontoResponse;
    // }

    public void salvarLogs(Id contaId) {
        if(contaId != null){
            this.log.setContaId(contaId);
        }

        this.log.salvar();
    }

    public class Discount {
        public Integer product_item_id { get; set; }
        public String discount_type { get; set; }
        public String percentage { get; set; }
        public Decimal amount { get; set; }
        public Integer quantity { get; set; }
        public Integer cycles { get; set; }
        public String id { get; set; }
        public String status { get; set; }
        public String created_at { get; set; }
        public String updated_at { get; set; }
        public ProductItem product_item { get; set; }
    }

    public class DiscountResponse {
        public Discount discount { get; set; }

        public Boolean integrouComSucesso() {
            return discount != null;
        }
    }

    public class Product {
        public Integer id { get; set; }
        public String name { get; set; }
        public String code { get; set; }
    }

    public class ProductItem {
        public Integer id { get; set; }
        public Product product { get; set; }
    }
}