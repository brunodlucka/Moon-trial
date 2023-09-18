/**
 * @Author: Gabriel Oliveira
 * @Descrição:
 * @Data: 02/12/2021
 */

public class FaturaVindiCallout extends BaseCallOut implements AnteciparParcelasUseCase.EmitirFaturaNoPeriodoCallout {
    Log log;
    
    public FaturaVindiCallout() {
        this.log = new Log();
    }
    
    public FaturaVindiCallout(Log log) {
        this.log = log;
    }
    
    public BillResponse cadastrar(Bill bills) {
        
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('CriaFaturaVindi')
        .setBody(JSON.serialize(bills))
        .send();
        
        if(erroServico())
        throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return (BillResponse) JSON.deserialize(response.getBody(), BillResponse.class);
    }
    
    public BillResponse consultarPor(String idAssinatura) {
        
        Map<String, String> paramsUrl = new Map<String, String>();
        paramsUrl.put('query', 'subscription_id:' + idAssinatura);
        paramsUrl.put('sort_by', 'created_at');
        paramsUrl.put('sort_order', 'desc');
        
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('ConsultaFaturaVindi')
        .setParams(paramsUrl)
        .send();
        
        if (erroServico())
        	throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
       
        BillResponse billResponse = (BillResponse)JSON.deserialize(response.getBody(), BillResponse.class);
        return billResponse;
    }

    public BillResponse consultarPorCliente(String customerId) {
        Map<String, String> paramsUrl = new Map<String, String>();
        paramsUrl.put('query', 'customer_id:' + customerId);
        paramsUrl.put('sort_by', 'created_at');
        paramsUrl.put('sort_order', 'desc');

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('ConsultaFaturaVindi')
        .setParams(paramsUrl)
        .send();

        if (erroServico())
            throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        BillResponse billResponse = (BillResponse)JSON.deserialize(response.getBody(), BillResponse.class);
        return billResponse;
    }

    public BillResponse consultarInadimplencia() {
        String URL_API_CONSULTA_ADIMPLENCIA_VINDI = 'due_at={0}+AND+payment_method_id={1}+AND+status=pending';
        Integer diasArmazenamento = ConfiguracaoEmpresaUtils.obterDiasParaCompensacaoBoleto();
        Date dataDeValidacao = Date.today().addDays(-diasArmazenamento);
        String dataFormatada = dataDeValidacao.format();
        String metodoPagamentoId = String.valueOf(ConfiguracaoEmpresaUtils.obterIdMetodoPagamento());

        String parametroURL = String.format(URL_API_CONSULTA_ADIMPLENCIA_VINDI, new String[]{dataFormatada, metodoPagamentoId});
        Map<String, String> params = new Map<String, String>();
        params.put('query', parametroURL);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaFaturaVindi')
            .setParams(params)
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        BillResponse billResponse = (BillResponse)JSON.deserialize(response.getBody(), BillResponse.class);
        return billResponse;
    }

    public FaturaAvulsaResponse consultarFatura(String faturaId) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaFaturaVindi')
            .addPath('/')
            .addPath(faturaId)
            .send();

        if (erroServico())
            throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        FaturaAvulsaResponse faturaResponse = (FaturaAvulsaResponse)JSON.deserialize(response.getBody(), FaturaAvulsaResponse.class);

        return faturaResponse;
    }

    public BillResponse consultarFaturasPagas(String assinaturaId, String data) {
        String url = String.format('status=paid+AND+subscription_id={0}', new String[] { assinaturaId });
        if (String.isNotEmpty(data)) { url += String.format('+AND+created_at%3E={0}', new String[] { data }); }

        Map<String, String> paramsUrl = new Map<String, String>();
        paramsUrl.put('query', url);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('ConsultaFaturaVindi')
        .setParams(paramsUrl)
        .send();

        if (erroServico())
            throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        BillResponse billResponse = (BillResponse)JSON.deserialize(response.getBody(), BillResponse.class);

        // incluindo pesquisa paginada na API
        Integer totalRegistros = response.getHeader('Total') != null ? Integer.valueOf(response.getHeader('Total')) : 0;
        Integer totalPorPagina = response.getHeader('Per-Page') != null ? Integer.valueOf(response.getHeader('Per-Page')) : 0;

        if (totalRegistros > totalPorPagina) {
            Integer qtdPaginas = Integer.valueOf(Math.ceil(totalRegistros / totalPorPagina));

            // começa na pagina 2, pois a pagina 1 já foi requisitada
            for (Integer pagina = 2; pagina <= qtdPaginas; pagina++) {
                Map<String, String> paramsUrlOriginal = paramsUrl;
                paramsUrlOriginal.put('page', String.valueOf(pagina));

                response = builder.setParams(paramsUrlOriginal).send();

                if (erroServico()) {
                    throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());
                }

                this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

                BillResponse billResponsePaginado = (BillResponse) JSON.deserialize(response.getBody(), BillResponse.class);

                if (billResponsePaginado != null && !billResponsePaginado.bills.isEmpty()) {
                    billResponse.bills.addAll(billResponsePaginado.bills);
                }
            }
        }

        return billResponse;
    }

    public BillResponse consultarFaturasEmAberto(String customerVindiId) {
        String url = 'customer_id={0}+AND+status!=paid+AND+status!=canceled&sort_by=due_at&sort_order=asc';

        String parametro = String.format(url, new String[] { customerVindiId });

        Map<String, String> paramsUrl = new Map<String, String>();
        paramsUrl.put('query', parametro);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('ConsultaFaturaVindi')
        .setParams(paramsUrl)
        .send();

        if (erroServico())
            throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        BillResponse billResponse = (BillResponse)JSON.deserialize(response.getBody(), BillResponse.class);

        return billResponse;
    }

    public BillResponse excluirFatura(String faturaId) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('DeletaFaturaVindi')
            .addPath('/')
            .addPath(faturaId)
            .send();

        if (erroServico())
            throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        BillResponse faturaResponse = (BillResponse)JSON.deserialize(response.getBody(), BillResponse.class);

        System.debug('faturaResponse...');
        System.debug(faturaResponse);

        return faturaResponse;
    }

    public BillResponse emitirFaturaNoPeriodo (String idDoPeriodoVindi) {
        HttpRestBuilder builder = new HttpRestBuilder();

        HttpResponse response = builder
            .setCustomSettings('CriarFaturaNoPeriodoVindi')
            .mergeEndpointField('{id}', String.valueOf(idDoPeriodoVindi))
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        
        if (response.getStatusCode() != StatusCode.CREATED) {
            return null;
        }
        
        return (BillResponse) JSON.deserialize(response.getBody(), BillResponse.class);
    }

    public void salvarLogs(SBQQ__Quote__c quote) {
        if(quote != null){
            this.log.setCotacao(quote.Id);
        }

        this.log.salvar();
    }

    public void salvarLogs(Id accountId) {
        this.log.setContaId(accountId);
        this.log.salvar();
    }

    public void salvarLogs() {
        this.log.salvar();
    }

    public class BillResponse implements AnteciparParcelasUseCase.EmitirFaturaNoPeriodoResponse {
        public BillExtension bill {get; set;}
        public List<BillExtension> bills { get; set; }
        public List<Error> errors { get; set; }
        public Boolean falhaNaChamada() {return errors?.size() > 0;}
    }

    public class FaturaAvulsaResponse {
        public BillExtension bill { get; set; }
        public Boolean integrouComSucesso() {return bill != null;}
    }

    public virtual class Bill {
        public String id { get; set; }
        public String customer_id { get; set; }
        public String code { get; set; }
        public String payment_method_code { get; set; }
        public String billing_at { get; set; }
        public List<BillItem> bill_items { get; set; }
        public String url { get; set; }
        public Period period { get; set; }
    }

    public class BillExtension extends Bill {
        public List<Charge> charges { get; set; }
        public Customer customer { get; set; }
        public DateTime due_at { get; set; }
        public String installments { get; set; }
        public String amount { get; set; }        
        public String status { get; set; }

        public Date obterDataVencimento() {
            if (this.due_at != null) {
                return this.due_at.date();
            }

            return null;
        }

        public Decimal obterValorRealFatura() {
            Decimal valorRealFatura = 0;
            for (Charge charge : this.charges) {
                if (charge.status != 'paid' && charge.status != 'canceled' && String.isNotEmpty(charge.amount)) {
                    valorRealFatura += Decimal.valueOf(charge.amount);
                }
            }
            return valorRealFatura;
        }
    }

    public class Period {
        public String id { get; set; }
        public String cycle { get; set; }
    }

    public class BillItem {
        public String id { get; set; }
        public String product_id { get; set; }
        public String amount { get; set; }
        public String quantity { get; set; }
        public Product product { get; set; }
        public ProductItem product_item { get; set; }
        public Discount discount { get; set; }
        public PricingSchema pricing_schema { get; set; }
    }

    public class Product {
        public String id { get; set; }
        public String name { get; set; }
        public String code { get; set; }
    }

    public class ProductItem {
        public String id { get; set; }
        public Product product { get; set; }
    }

    public virtual class Charge {
        public string status { get; set; } 
        public String amount { get; set; }
        public DateTime due_at { get; set; }
        public DateTime paid_at { get; set; } 
        public String print_url { get; set; } 
        public String id { get; set; } 
        public PaymentMethod payment_method { get; set; }
        public String payment_method_code { get; set; }
        public LastTransaction last_transaction { get; set; }

        public Boolean isCobrancaBoleto() {
            return this.payment_method.code == 'bank_slip';
        }

        public Boolean isDebitoEmConta() {
            return VindiUtils.PaymentTypeBankDebit.equalsIgnoreCase(payment_method.type);
        }
    }

    public virtual class Customer {
        public Integer id { get; set; }
        public string name { get; set; }
        public string email { get; set; }
    }

    public class PaymentMethod {
        public String id { get; set; }
        public String public_name { get; set; }
        public String name { get; set; }
        public String code { get; set; }
        public String type { get; set; }
    }

    public class Discount {
        public Integer id { get; set; }
        public String discount_type { get; set; }
        // public object percentage { get; set; }
        public string amount { get; set; }
        public String quantity { get; set; }
        public Integer cycles { get; set; }
    }

    public class PricingSchema {
        public string price { get; set; }
        public string schema_type { get; set; }
    }

    public class LastTransaction {
        public GatewayResponseFields gateway_response_fields { get; set; }
    }

    public class GatewayResponseFields {
        public string typable_barcode { get; set; }
    }
}