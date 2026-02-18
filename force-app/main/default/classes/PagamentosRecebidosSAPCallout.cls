public class PagamentosRecebidosSAPCallout extends BaseCallOut{
    Log log;
    TokenSAP token;

    public PagamentosRecebidosSAPCallout(Log log) {
        this.log = log;
        this.token = new TokenSAP(this.log);
    }

    public PagamentosRecebidosSAPCallout(Log log, TokenSAP token) {
        this.log = log;
        this.token = token;
    }
    
    public Desconto registrarPagamentoRecebido(Desconto desconto) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarPagamentosRecebidosSAP')
            .setBody(JSON.serialize(desconto, true))
            .setHeader(header)
            .send();
        
        desconto = (Desconto)JSON.deserialize(response.getBody(), Desconto.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return desconto;
    }

    public DescontoListResponse obterDescontoDeArredondamento(String docEntry) {

        String descricao = 'ARDT-{' + docEntry + '}';

        String descricaoEncoded = EncodingUtil.urlEncode(descricao, 'UTF-8');
        descricaoEncoded = descricaoEncoded.replace('+', '%20');

        String filtro = '?$filter=U_MON_IdFatura+eq+\'' + descricaoEncoded + '\'+&$orderby=DocNum+desc&$top=1';

        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultarPagamentosRecebidosSAP')
            .addPath(filtro)
            .setHeader(header)
            .send();
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);  
        
        return (DescontoListResponse) JSON.deserialize(response.getBody(), DescontoListResponse.class);
    }

    public Desconto obterPagamentoRecebido(String docEntry) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultarPagamentosRecebidosSAP')
            .addPath('(' + docEntry + ')')
            .setHeader(header)
            .send();
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);            
        
        return (Desconto) JSON.deserialize(response.getBody(), Desconto.class);
    }

    public Integer cancelarPagamentoRecebido(String docEntry) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CancelarPagamentosRecebidosSAP')
            .setHeader(header)
            .mergeEndpointField('{id}', docEntry)
            .send();
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);            
        
        return response.getStatusCode();
    }

    public PaymentEntryResponse obterPaymentDiscount(String docEntry) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaPaymentDiscount')
            .addPath(docEntry)
            .setHeader(header)
            .send();

        return (PaymentEntryResponse) JSON.deserialize(response.getBody(), PaymentEntryResponse.class);
    }

    public class DescontoListResponse { 
        public List<Desconto> value {get; set;}
    }

    public class Desconto {
        public String CardCode { get; set; }
        public Integer BPLID {get; set;}
        public String DocEntry { get; set; }
        public String DocNum { get; set; }
        public String TransNum { get; set; }
        public String DocType { get; set; }
        public String DocDate { get; set; }
        public String DueDate { get; set; }
        public String Remarks { get; set; }
        public String CashAccount { get; set; }
        public Decimal CashSum { get; set; }
        public String JournalRemarks { get; set; }
        public String U_MON_IdFatura { get; set; }
        public PaymentInvoices[] PaymentInvoices { get; set; }

        public Boolean pedidoCriado() {return String.isNotBlank(CardCode);}
    }
    
    public class PaymentInvoices {
        public String DocEntry { get; set; }
        public String InvoiceType { get; set; }
        public Decimal SumApplied { get; set; }
        public Integer InstallmentId { get; set; }
        public String DistributionRule { get; set; }
    }

    public class PaymentEntryResponse {
        public List<PaymentEntry> value { get; set; }
    }

    public class PaymentEntry {
        public String PaymentEntry { get; set; }
    }

}