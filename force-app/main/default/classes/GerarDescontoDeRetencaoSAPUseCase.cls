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
    String categoriaSap;

    public GerarDescontoDeRetencaoSAPUseCase(SBQQ__Subscription__c assinatura, Log log, TokenSap token) {
        this.assinatura = assinatura;
        this.log = log;
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(log);
        this.contaRepo = new AccountRepository();
    }

    public void iniciar() {
        try {
            Account conta = contaRepo.obterPorId(assinatura.SBQQ__Account__c);
            PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
            desconto = this.pagamentosRecebidosSAPCallout.criarDescontoRetencao(montarDescontoDeRetencao(assinatura, conta));
            System.debug('desconto API: ' + desconto);
            log.salvar();
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    private PagamentosRecebidosSAPCallout.Desconto montarDescontoDeRetencao(SBQQ__Subscription__c assinatura, Account conta) {
        PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
        PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();

        desconto.CardCode = conta.Id_SAP__c;
        desconto.BPLID = UM;
        desconto.DocType  = DOC_TYPE;
        desconto.DocDate = String.valueOf(Datetime.now());
        desconto.DueDate = String.valueOf(Datetime.now());
        desconto.Remarks = REMARKS;
        desconto.CashAccount = CASHACCOUNT;
        desconto.CashSum = 220.36;// Valor do desconto em montante. Deverá ser o resultado do cálculo [Valor do campo "Desconto a ser aplicado"] / [100] * [Valor do campo "Ciclos a serem descontados"] / [Valor do campo "product_items -> cycles" retornado da consulta [GET] https://sandbox-app.vindi.com.br/api/v1/subscriptions/id] * [Valor do campo "Valor_Total_Bruto_da_Assinatura__c" do registro de Inscrição que está recebendo o desconto].
        desconto.JournalRemarks = 'Desconto de retenção na assinatura ' + assinatura.Name;  // Deverá ser enviado "Desconto de retenção na assinatura X", onde "X" deverá ser substituído pelo campo Name do registro de Inscrição que está recebendo o desconto.

        paymentInvoices.DocEntry = assinatura.SBQQ__QuoteLine__r.DocEntry__c;  // Campo DocEntry__c do registro de Linha de Cotação relacionado à Inscrição (por meio do campo SBQQ__OriginalQuoteLine__c) que está recebendo o desconto.
        paymentInvoices.InvoiceType = INVOICETYPE;
        paymentInvoices.SumApplied = 220.36;
        paymentInvoices.InstallmentId = UM;
        paymentInvoices.DistributionRule = DISTRIBUTIONRULE;

        desconto.PaymentInvoices = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>{paymentInvoices};

        return desconto;

    }

}