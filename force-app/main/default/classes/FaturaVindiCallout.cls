/**
 * @Author: Gabriel Oliveira
 * @Descrição:
 * @Data: 02/12/2021
 */

public class FaturaVindiCallout extends BaseCallOut {

    String ordenacao;
    Log log;
    
    public FaturaVindiCallout() {
        this.log = new Log();
    }
    
    public FaturaVindiCallout(Log log) {
        this.log = log;
    }

    public FaturaVindiCallout setOrdenacao(String ordenacao){
        this.ordenacao = ordenacao;
        return this;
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
        
        String quantidadeDeRegistros = '50';
        
        Map<String, String> paramsUrl = new Map<String, String>();
        paramsUrl.put('query', 'subscription_id:' + idAssinatura);
        paramsUrl.put('sort_by', 'created_at');
        paramsUrl.put('sort_order', 'desc');
        paramsUrl.put('per_page', quantidadeDeRegistros);
        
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
        Decimal totalRegistros = response.getHeader('Total') != null ? Decimal.valueOf(response.getHeader('Total')) : 0;
        Decimal totalPorPagina = response.getHeader('Per-Page') != null ? Decimal.valueOf(response.getHeader('Per-Page')) : 0;

        if (totalRegistros > totalPorPagina) {
            Decimal qtdPaginas = Math.ceil(totalRegistros / totalPorPagina);

            // começa na pagina 2, pois a pagina 1 já foi requisitada
            for (Integer pagina = 2; pagina <= qtdPaginas; pagina++) {

                paramsUrl.put('page', String.valueOf(pagina));
                
                HttpRestBuilder builderUrlAddPage = new HttpRestBuilder();
                response = builderUrlAddPage
                .setCustomSettings('ConsultaFaturaVindi')
                .setParams(paramsUrl)
                .send();

                if (erroServico()) {
                    throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());
                }

                this.log.add(builderUrlAddPage.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

                BillResponse billResponsePaginado = (BillResponse) JSON.deserialize(response.getBody(), BillResponse.class);

                if (billResponsePaginado != null && !billResponsePaginado.bills.isEmpty()) {
                    billResponse.bills.addAll(billResponsePaginado.bills);
                }
            }
        }

        return billResponse;
    }

    public static Map<String, Integer> preencherFaturasPagas(String assinaturaVindiId, Log log){
        FaturaVindiCallout faturaCallOut = new FaturaVindiCallout(log);

        Map<String, Integer> faturasPagasMap = new Map<String, Integer>();

        String consultaUrl = String.format('status=paid+AND+subscription_id={0}', new String[] { assinaturaVindiId });
        FaturaVindiCallout.BillResponse billResponse = faturaCallOut.consultarFaturasVindi(consultaUrl);

        for(FaturaVindiCallout.Bill bill : billResponse.bills) {
            for(FaturaVindiCallout.BillItem billItem : bill.bill_items) {

                if(billItem.amount != null && Decimal.ValueOf(billItem.amount) > 0){
                    if(faturasPagasMap.containsKey( billItem.product_item.Id)){
                        faturasPagasMap.put(billItem.product_item.Id, faturasPagasMap.get(billItem.product_item.Id) + 1);
                    }else{
                        faturasPagasMap.put(billItem.product_item.Id, 1);
                    }
                }
            }
        }
        return faturasPagasMap;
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

    public BillResponse consultarFaturasVindi(String consultaUrl) {

        String ordenacao = this.ordenacao ?? 'desc';

        String quantidadeDeRegistros = '50';
        Map<String, String> paramsUrl = new Map<String, String>();
        paramsUrl.put('sort_by', 'created_at');
        paramsUrl.put('sort_order', ordenacao);
        paramsUrl.put('query', consultaUrl);
        paramsUrl.put('per_page', quantidadeDeRegistros);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('ConsultaFaturaVindi')
        .setParams(paramsUrl)
        .send();

        if (erroServico()){
            throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());
        }

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

        BillResponse billResponse = (BillResponse)JSON.deserialize(response.getBody(), BillResponse.class);

        // incluindo pesquisa paginada na API
        Decimal totalRegistros = response.getHeader('Total') != null ? Decimal.valueOf(response.getHeader('Total')) : 0;
        Decimal totalPorPagina = response.getHeader('Per-Page') != null ? Decimal.valueOf(response.getHeader('Per-Page')) : 0;

        if (totalRegistros > totalPorPagina) {
            Decimal qtdPaginas = Math.ceil(totalRegistros / totalPorPagina);

            // começa na pagina 2, pois a pagina 1 já foi requisitada
            for (Integer pagina = 2; pagina <= qtdPaginas; pagina++) {

                paramsUrl.put('page', String.valueOf(pagina));
                
                HttpRestBuilder builderUrlAddPage = new HttpRestBuilder();
                response = builderUrlAddPage
                .setCustomSettings('ConsultaFaturaVindi')
                .setParams(paramsUrl)
                .send();

                if (erroServico()) {
                    throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());
                }

                this.log.add(builderUrlAddPage.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

                BillResponse billResponsePaginado = (BillResponse) JSON.deserialize(response.getBody(), BillResponse.class);

                if (billResponsePaginado != null && !billResponsePaginado.bills.isEmpty()) {
                    billResponse.bills.addAll(billResponsePaginado.bills);
                }
            }
        }

        return billResponse;
    }

    public BillResponse consultarFaturasPagas(String customerVindiId) {
        String url = 'customer_id={0}+AND+status=paid';

        String consultaUrl = String.format(url, new String[] { customerVindiId });
        
        return this.consultarFaturasVindi(consultaUrl);        
    }

    public BillResponse consultarFaturasEmAberto(String customerVindiId) {
        String url = 'customer_id={0}+AND+status!=paid+AND+status!=canceled';

        String consultaUrl = String.format(url, new String[] { customerVindiId });
        
        return this.consultarFaturasVindi(consultaUrl);        
    }

    public BillResponse consultarFaturasEmAbertoPorAssinatura(String assinaturaVindiId) {
        String url = 'subscription_id={0}+AND+status!=paid+AND+status!=canceled';

        String consultaUrl = String.format(url, new String[] { assinaturaVindiId });
        
        return this.consultarFaturasVindi(consultaUrl);        
    }

    public BillResponse consultarFaturasPagasPorAssinatura(String assinaturaVindiId) {
        String url = 'subscription_id={0}+AND+status=paid';

        String consultaUrl = String.format(url, new String[] { assinaturaVindiId });
        
        return this.consultarFaturasVindi(consultaUrl);        
    }

    public BillResponse consultarTodasAsFaturasPorAssinatura(String assinaturaVindiId) {
        String url = 'subscription_id={0}+AND+status!=canceled';

        String consultaUrl = String.format(url, new String[] { assinaturaVindiId });
        
        return this.consultarFaturasVindi(consultaUrl);        
    }

    public BillResponse consultarTodasAsFaturasPorAssinatura(String assinaturaVindiId, String ordenacao) {

        if(ordenacao != null){
            this.ordenacao = ordenacao;
        }

        return this.consultarTodasAsFaturasPorAssinatura(assinaturaVindiId);    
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

    public BillResponse emitirCobrancaNaFatura (String idFatura) {
        HttpRestBuilder builder = new HttpRestBuilder();

        HttpResponse response = builder
            .setCustomSettings('EmitirCobrancaNaFatura')
            .mergeEndpointField('{id}', idFatura)
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        
        if (response.getStatusCode() != StatusCode.CREATED) {
            return null;
        }
        
        return (BillResponse) JSON.deserialize(response.getBody(), BillResponse.class);
    }

    public MovementResponse abaterFatura(String billId, Decimal valorParaAbater, String descricao){

        HttpRestBuilder builder = new HttpRestBuilder();

        MovementRequest movimentoFinanceiro = new MovementRequest();
        movimentoFinanceiro.amount = valorParaAbater;
        movimentoFinanceiro.bill_id = billId;
        movimentoFinanceiro.description = descricao;
        movimentoFinanceiro.movement_type = 'credit';
        movimentoFinanceiro.origin = 'bill_credit';

        HttpResponse response = builder
            .setCustomSettings('CriaMovimentoFinanceiroVindi')
            .setBody(JSON.serialize(movimentoFinanceiro))
            .send();

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        
        return (MovementResponse) JSON.deserialize(response.getBody(), MovementResponse.class);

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

    public class MovementRequest {
        public Decimal amount { get; set; }  
        public String movement_type { get; set; }   
        public String origin { get; set; }     
        public String bill_id { get; set; }     
        public String description { get; set; } 
    }

    public class MovementResponse {
        public String id { get; set; }
        public Decimal amount { get; set; }  
        public String movement_type { get; set; }   
        public String description { get; set; }  
        public String status { get; set; }
        public BillExtension bill {get; set;}
        public List<Error> errors { get; set; }
        public Boolean falhaNaChamada() {return errors?.size() > 0;}
    }

    public class BillResponse {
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
        public Datetime created_at { get; set; }
    }

    public class BillExtension extends Bill {
        public List<Charge> charges { get; set; }
        public Customer customer { get; set; }
        public DateTime due_at { get; set; }
        public String installments { get; set; }
        public String amount { get; set; }        
        public String status { get; set; }

        public Date obterDataVencimento() {
            return this.due_at != null ? this.due_at.date() : null;
        }

        public Decimal obterValorRealFatura() {
            Decimal valorRealFatura = 0;

            if (this.charges != null) {
                for (Charge charge : this.charges) {
                    if (charge.status != 'paid' && charge.status != 'canceled' && String.isNotEmpty(charge.amount)) {
                        valorRealFatura += Decimal.valueOf(charge.amount);
                    }
                }
            }

            return valorRealFatura;
        }

        public Charge getOriginalCharge() {
            return (charges == null || charges.size() == 0) ? null : charges.get(0);
        }
    }

    public class Period {
        public String id { get; set; }
        public String cycle { get; set; }
        public DateTime billing_at { get; set; }
        public DateTime start_at { get; set; }
        public DateTime end_at { get; set; }
    }

    public class BillItem {
        public String id { get; set; }
        public String product_id { get; set; }
        public String description { get; set; }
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
            return 
            VindiUtils.PaymentTypeBankSlip.equalsIgnoreCase(payment_method.type) 
            || 
            VindiUtils.PaymentTypeOnlineBankSlip.equalsIgnoreCase(payment_method.type);
        }

        public Boolean isDebitoEmConta() {
            return VindiUtils.PaymentTypeBankDebit.equalsIgnoreCase(payment_method.type);
        }

        public Boolean isCartaoDeCredito() {
            return VindiUtils.PaymentTypeCreditCard.equalsIgnoreCase(payment_method.type);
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
        public String id { get; set; }
        public String discount_type { get; set; }
        public Decimal percentage { get; set; }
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
        public String status { get; set; }
    }

    public class GatewayResponseFields {
        public string typable_barcode { get; set; }
    }
}