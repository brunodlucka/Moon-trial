public class GerarDescontoDeRetencaoSAPUseCase {
	private static final Integer UM = 1;
    private static final String DOC_TYPE = 'C';
    private static final String REMARKS = 'ABATIMENTO TX.MANUTENÇÃO';
    private static final String CASHACCOUNT = '441010002';
    private static final String INVOICETYPE = 'it_Invoice';
    private static final String DISTRIBUTIONRULE = '11212200';

    ParcelaSAPCallout parcelaSAPCallout;
    PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;
    Log log;
    TokenSAP token;
    SBQQ__Subscription__c assinatura;
    AccountRepository contaRepo;
    QuoteLineRepository quoteLineRepo;
    String categoriaSap;
    EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso parametros;

    public PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();

    Set<Integer> parcelinhasParaDescontar;

    public GerarDescontoDeRetencaoSAPUseCase(SBQQ__Subscription__c assinatura, Log log, EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso parametros, Set<Integer> parcelinhasParaDescontar) {
        this.parcelinhasParaDescontar = parcelinhasParaDescontar;
        this.assinatura = assinatura;
        this.log = log;
        this.token = new TokenSAP(this.log);
        this.parametros = parametros;
        this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);
        this.contaRepo = new AccountRepository();
        this.quoteLineRepo = new QuoteLineRepository();
    }

    public void iniciar() {
        try {
            Account conta = contaRepo.obterPorId(assinatura.SBQQ__Account__c);
            SBQQ__QuoteLine__c linha = quoteLineRepo.obterPorId(assinatura.SBQQ__QuoteLine__c);
            desconto = this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(montarDescontoDeRetencao(assinatura, conta, linha, parametros.valorTotalDesconto));
        } catch (Exception ex) {
            System.debug('GerarDescontoDeRetencaoSAPUseCase Exception >>>> ');
            System.debug(ex.getMessage());
            System.debug(ex.getStackTraceString());
            new Log().excecao(ex);
        }
    }

    private PagamentosRecebidosSAPCallout.Desconto montarDescontoDeRetencao(SBQQ__Subscription__c assinatura, Account conta, SBQQ__QuoteLine__c linha, Decimal valorTotalDesconto) {
        PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
        desconto.PaymentInvoices = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();

        desconto.CardCode = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
        desconto.BPLID = UM;
        desconto.DocType  = DOC_TYPE;
        desconto.DocDate = String.valueOf(Datetime.now());
        desconto.DueDate = String.valueOf(Datetime.now());
        desconto.Remarks = REMARKS;
        desconto.CashAccount = CASHACCOUNT;
        desconto.CashSum = valorTotalDesconto;
        desconto.JournalRemarks = 'Desconto de retenção na assinatura ' + assinatura.Name;

        if (this.parcelinhasParaDescontar != null) {
            for (Integer numParcelinha : this.parcelinhasParaDescontar) {
                PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                paymentInvoices.DocEntry = linha.DocEntry__c;
                paymentInvoices.InvoiceType = INVOICETYPE;
                paymentInvoices.SumApplied = valorTotalDesconto / this.parametros.ciclosDescontados;
                paymentInvoices.InstallmentId = numParcelinha;
                paymentInvoices.DistributionRule = DISTRIBUTIONRULE;
                desconto.PaymentInvoices.add(paymentInvoices);
            }
        } else {
            PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
            paymentInvoices.DocEntry = linha.DocEntry__c;
            paymentInvoices.InvoiceType = INVOICETYPE;
            paymentInvoices.SumApplied = desconto.CashSum;
            paymentInvoices.InstallmentId = UM;
            paymentInvoices.DistributionRule = DISTRIBUTIONRULE;
            desconto.PaymentInvoices.add(paymentInvoices);
        }

        return desconto;
    }
}