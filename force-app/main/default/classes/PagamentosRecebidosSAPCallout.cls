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

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriarPagamentosRecebidosSAP')
            .setBody(JSON.serialize(desconto, true))
            .setHeader(header)
            .send();
        
        System.debug('response API: ' + response);
        desconto = (Desconto)JSON.deserialize(response.getBody(), Desconto.class);
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_SAP);
        System.debug('DESCONTO API: ' + desconto);
        return desconto;
    }

    public class Desconto {
        public String CardCode { get; set; } // Campo Id_SAP__c do registro de Conta.
        public Integer BPLID {get; set;} // Fixo 1.
        public String DocType { get; set; } // Fixo "C".
        public String DocDate { get; set; } // Data e hora atuais.
        public String DueDate { get; set; } // Data e hora atuais.
        public String Remarks { get; set; } // Fixo "ABATIMENTO TX.MANUTENÇÃO".
        public String CashAccount { get; set; } // Fixo "441010002".
        public Decimal CashSum { get; set; } // Valor do desconto em montante. Deverá ser o resultado do cálculo [Valor do campo "Desconto a ser aplicado"] / [100] * [Valor do campo "Ciclos a serem descontados"] / [Valor do campo "product_items -> cycles" retornado da consulta [GET] https://sandbox-app.vindi.com.br/api/v1/subscriptions/id] * [Valor do campo "Valor_Total_Bruto_da_Assinatura__c" do registro de Inscrição que está recebendo o desconto].
        public String JournalRemarks { get; set; }  // Deverá ser enviado "Desconto de retenção na assinatura X", onde "X" deverá ser substituído pelo campo Name do registro de Inscrição que está recebendo o desconto.
        public PaymentInvoices[] PaymentInvoices { get; set; }

        public Boolean pedidoCriado() {return String.isNotBlank(CardCode);}
    }
    
    public class PaymentInvoices {
        public String DocEntry { get; set; } // Campo DocEntry__c do registro de Linha de Cotação relacionado à Inscrição (por meio do campo SBQQ__OriginalQuoteLine__c) que está recebendo o desconto.
        public String InvoiceType { get; set; } // Fixo "it_Invoice".
        public Decimal SumApplied { get; set; } // Mesmo valor do elemento "CashSum" (valor do desconto em montante).
        public Integer InstallmentId { get; set; } // Fixo 1.
        public String DistributionRule { get; set; } // Fixo "11212200".
    }

}
