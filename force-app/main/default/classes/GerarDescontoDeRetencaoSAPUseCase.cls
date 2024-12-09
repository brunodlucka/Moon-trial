public class GerarDescontoDeRetencaoSAPUseCase {
	private static final Integer UM = 1;
    private static final String DOC_TYPE = 'C';
    private static final String REMARKS = 'ABATIMENTO TX.MANUTENÇÃO';
    private static final String CASHACCOUNT = '441010002';
    private static final String INVOICETYPE = 'it_Invoice';
    private static final String DISTRIBUTIONRULE = '11212200';

    PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;
    Log log;
    SBQQ__Subscription__c assinatura;
    AccountRepository contaRepo;
    QuoteLineRepository quoteLineRepo;
    String categoriaSap;
    EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso parametros;

    public PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();

    public GerarDescontoDeRetencaoSAPUseCase(SBQQ__Subscription__c assinatura, Log log, EfetuarProcessoDescontoRetencaoUseCase.ParametrosProcesso parametros) {
        this.assinatura = assinatura;
        this.log = log;
        this.parametros = parametros;
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(log);
        this.contaRepo = new AccountRepository();
        this.quoteLineRepo = new QuoteLineRepository();
    }

    public void iniciar() {
        try {
            Account conta = contaRepo.obterPorId(assinatura.SBQQ__Account__c);
            SBQQ__QuoteLine__c linha = quoteLineRepo.obterPorId(assinatura.SBQQ__QuoteLine__c);
            desconto = this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(montarDescontoDeRetencao(assinatura, conta, parametros.descontoAplicado, parametros.ciclosDescontados, parametros.cycles, linha));
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private PagamentosRecebidosSAPCallout.Desconto montarDescontoDeRetencao(SBQQ__Subscription__c assinatura, Account conta, Decimal descontoAplicado, Decimal ciclosDescontados, Integer cycles, SBQQ__QuoteLine__c linha) {
        PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
        PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();

        desconto.CardCode = conta.Id_SAP_txt__c ?? conta.Id_SAP__c;
        desconto.BPLID = UM;
        desconto.DocType  = DOC_TYPE;
        desconto.DocDate = String.valueOf(Datetime.now());
        desconto.DueDate = String.valueOf(Datetime.now());
        desconto.Remarks = REMARKS;
        desconto.CashAccount = CASHACCOUNT;
        desconto.CashSum = assinatura.Valor_Total_Liquido_da_Assinatura__c / linha.CiclosDePagamento__c * (descontoAplicado / 100) * ciclosDescontados;
        desconto.JournalRemarks = 'Desconto de retenção na assinatura ' + assinatura.Name;

        paymentInvoices.DocEntry = linha.DocEntry__c;
        paymentInvoices.InvoiceType = INVOICETYPE;
        paymentInvoices.SumApplied = desconto.CashSum;
        paymentInvoices.InstallmentId = UM;
        paymentInvoices.DistributionRule = DISTRIBUTIONRULE;

        desconto.PaymentInvoices = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>{paymentInvoices};

        return desconto;

    }

}