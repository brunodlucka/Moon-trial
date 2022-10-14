public class PagamentosRecebidosSAPCallout extends BaseCallOut{
    Log log;
    TokenSAP token;

    public PagamentosRecebidosSAPCallout(Log log) {
        this.log = log;
        this.token = new TokenSAP(this.log);
    }
    
    public Desconto criarDescontoRetencao(Desconto desconto) {
        Map<String,String> header = new Map<String,String>();
        header.put('Cookie', this.token.obter());
        System.debug('header API: ' + header);

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarPagamentosRecebidosSAP')
            .setBody(JSON.serialize(desconto, true))
            .setHeader(header)
            .send();
        
        System.debug('response API: ' + response);
        desconto = (Desconto)JSON.deserialize(response.getBody(), Desconto.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        return desconto;
    }

    public class Desconto {
        public String CardCode { get; set; }
        public Integer BPLID {get; set;}
        public String DocType { get; set; }
        public String DocDate { get; set; }
        public String DueDate { get; set; }
        public String Remarks { get; set; }
        public String CashAccount { get; set; }
        public Decimal CashSum { get; set; }
        public String JournalRemarks { get; set; } 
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

}