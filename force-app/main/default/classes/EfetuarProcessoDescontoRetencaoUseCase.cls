public class EfetuarProcessoDescontoRetencaoUseCase {
    public static final String ATIVO = 'active';

    public void executar(ParametrosProcesso parametroProcesso) {
        System.debug('EfetuarProcessoDescontoRetencaoUseCase');
        System.enqueueJob(new GerarDesconto(parametroProcesso));
    }

    public class GerarDesconto extends EfetuarDescontoAssinaturaAbstract implements Queueable, Database.AllowsCallouts {
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        ParametrosProcesso parametroProcesso;

        public GerarDesconto(ParametrosProcesso parametroProcesso) {
            super(parametroProcesso.idAssinatura, parametroProcesso.idCaso, parametroProcesso.ciclosDescontados);
            this.parametroProcesso = parametroProcesso;

            this.valorMensalDesconto = (obterValorMensalVindi() * (this.parametroProcesso.descontoAplicado / 100)).setScale(2);
            this.valorTotalDesconto = this.valorMensalDesconto * this.ciclosDescontados;
            
            this.itemDeManutencao = this.factoryItemManut.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, this.ciclosDescontados, this.valorTotalDesconto, this.parametroProcesso.descontoAplicado, this.valorTotalDesconto / this.ciclosDescontados);
        }

        public void execute(QueueableContext context) {
            executar();
        }

        public Decimal obterValorMensalVindi() {
            return (this.assinatura.SBQQ__NetPrice__c / this.assinatura.SBQQ__QuoteLine__r.CiclosDePagamento__c).setScale(2, RoundingMode.DOWN) * this.assinatura.SBQQ__Quantity__c;
        }

        protected override void atualizarCaso() { }

        protected override DescontoAssinaturaVindiCallout.Discount montarPayloadDescontoVindi() {
            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
            desconto.product_item_id = Integer.valueOf(this.assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
            desconto.discount_type = 'percentage';
            desconto.percentage = String.valueOf(this.parametroProcesso.descontoAplicado);
            desconto.cycles = Integer.valueOf(this.ciclosDescontados);
            return desconto;
        }

        protected override void realizarOperacoesSAP() {
            PagamentosRecebidosSAPCallout.Desconto response = this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(montarPayloadDescontoSAP());
            this.itemDeManutencao.DocEntry__c = response.DocEntry;
            this.itemDeManutencao.DocNum__c = response.DocNum;
            this.itemDeManutencao.TransNum__c = response.TransNum;
        }

        private PagamentosRecebidosSAPCallout.Desconto montarPayloadDescontoSAP() {
            PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
            desconto.PaymentInvoices = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();
    
            desconto.CardCode = this.assinatura.SBQQ__Account__r.Id_SAP_txt__c ?? this.assinatura.SBQQ__Account__r.Id_SAP__c;
            desconto.BPLID = 1;
            desconto.DocType  = 'C';
            desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
            desconto.CashAccount = codeSAP.DescontoCashAccount__c;
            desconto.DocDate = String.valueOf(Datetime.now());
            desconto.DueDate = String.valueOf(Datetime.now());
            desconto.CashSum = this.valorTotalDesconto;
            desconto.JournalRemarks = 'Desconto de retenção na assinatura - ' + this.itemDeManutencao.Name + ' - ' + this.assinatura.Name;
    
            if (!this.parcelinhasParaDescontar.isEmpty()) {
                for (Integer numParcelinha : this.parcelinhasParaDescontar.keySet()) {
                    PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                    paymentInvoices.DocEntry = this.assinatura.SBQQ__QuoteLine__r.DocEntry__c;
                    paymentInvoices.InvoiceType = 'it_Invoice';
                    paymentInvoices.SumApplied = this.valorTotalDesconto / this.ciclosDescontados;
                    paymentInvoices.InstallmentId = numParcelinha;
                    paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
                    desconto.PaymentInvoices.add(paymentInvoices);
                }
            } else {
                PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                paymentInvoices.DocEntry = this.assinatura.SBQQ__QuoteLine__r.DocEntry__c;
                paymentInvoices.InvoiceType = 'it_Invoice';
                paymentInvoices.SumApplied = desconto.CashSum;
                paymentInvoices.InstallmentId = 1;
                paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
                desconto.PaymentInvoices.add(paymentInvoices);
            }
    
            return desconto;
        }
    }

    public class ParametrosProcesso {
        public String idAssinatura;
        public Decimal descontoAplicado;
        public Decimal ciclosDescontados;
        public Integer cycles;
        public String idCaso;
        public Decimal valorTotalDesconto;
    }
}