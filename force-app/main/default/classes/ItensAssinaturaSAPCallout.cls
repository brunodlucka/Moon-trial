/**
 * @Author: Bruno Pereira
 * @Descrição: Integração com apis de Itens de Assinatura do SAP
 * @Data: 29/09/2021
 */

public class ItensAssinaturaSAPCallout extends BaseCallOut {
    Log log;
    TokenSAP token;

    public ItensAssinaturaSAPCallout(Log log) {
        this.log = log;
        this.token = new TokenSAP(this.log);
    }

    public ItensAssinaturaSAPCallout(Log log, TokenSAP token) {
        this.log = log;
        this.token = token;
    }

    public ProductItemsResponse consultarTodosProductItemsDoSAP(){
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        header.put('Prefer', 'odata.maxpagesize=50');

        Map<String, String> mapParams = new Map<String, String>();
        mapParams.put('$select', 'ItemCode,ItemName,Properties1');
        String filtrosProdutosAtivos = 'ItemCode+eq+\'0000002\'';
        System.debug(filtrosProdutosAtivos);
        mapParams.put('$filter',filtrosProdutosAtivos);

        HttpRestBuilder builder = new HttpRestBuilder();
          response = builder
          .setCustomSettings('ConsultaItensAssinaturaSAP')
          .setParams(mapParams)
          .setHeader(header)
          .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP );
        ProductItemsResponse productItemsResponse = ((ProductItemsResponse)JSON.deserialize(response.getBody(), ProductItemsResponse.class));
        return productItemsResponse;
    }

    public void salvarLogs() {
        this.log.salvar();
    }

    public class Value {
        public String ItemCode { get; set; }
        public String ItemName { get; set; }
        public String Properties1 { get; set; }
    }

    public class Error {
        public Integer code { get; set; }
        public Message message { get; set; }
    }

    public class Message {
        public String lang { get; set; }
        public String value { get; set; }
    }

    public class ProductItemsResponse {
        public List<Value> value { get; set; }
        public Error error { get; set; }
    }
}