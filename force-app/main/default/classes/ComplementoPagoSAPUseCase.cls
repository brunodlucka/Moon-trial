/**
 * UseCase utilizada para registrar no SAP o pagamento recebido de complemento de reserva. [8086]
 * Autor: Leonardo Barão
 * Data: 14/09/2024
 */
public class ComplementoPagoSAPUseCase {

    @future(callout=true) 
    public static void executarAsync(Id resgateId, Decimal valorPago) {
        new ComplementoPagoSAP(resgateId, valorPago).executar();
    }

    public class ComplementoPagoSAP {
        Log log;
        Decimal valorPago;
        Resgate__c resgate;
        ComplementoSAP__b complementoSAP;

        PagamentosRecebidosSAPCallout incomingPaymentsSAPCallout;

        public ComplementoPagoSAP(Id resgateId, Decimal valorPago) {
            this.valorPago = valorPago;
            this.log = new Log();
            this.incomingPaymentsSAPCallout = new PagamentosRecebidosSAPCallout(this.log);
            this.resgate = new ResgateRepository().obterPorId(resgateId);
        }

        public void executar() {
            try {
                obterDocEntryComplementoParcelaSAP();
                enviarPagamentoRecebidoComplementoSAP();
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.resgate.Conta__c);
                this.log.salvar();
            }
        }

        private void obterDocEntryComplementoParcelaSAP() {
            List<ComplementoSAP__b> resultComplementoDocs = [SELECT Id, DocEntry__c, DocNum__c, TransNum__c FROM ComplementoSAP__b WHERE Resgate__c =: this.resgate.Id 
                                                            AND TipoDocumento__c =: TipoDocumentoSAPPickListValues.PARCELA];

            if (!resultComplementoDocs.isEmpty()) { 
                this.complementoSAP = resultComplementoDocs[0]; 
            } else if (Test.isRunningTest()) {
                this.complementoSAP = new ComplementoSAP__b(DocEntry__c = '133133');
            } else {
                throw new GenericException(String.format('Não foi encontrado DocEntry de Invoice para registrar o pagamento recebido - {0}', new List<String> { this.resgate.Name }));
            }
        }

        private void enviarPagamentoRecebidoComplementoSAP() {
            PagamentosRecebidosSAPCallout.Desconto incomingPayments = new PagamentosRecebidosSAPCallout.Desconto();
            incomingPayments.CardCode = this.resgate.Conta__r.Id_SAP__c;
            incomingPayments.BPLID = 1;
            incomingPayments.DocType  = 'C';
            incomingPayments.DocDate = String.valueOf(Date.today());
            incomingPayments.DueDate = String.valueOf(Date.today());
            incomingPayments.Remarks = 'ABATIMENTO COMPLEMENTO RESERVA';
            incomingPayments.CashAccount = '441010002';
            incomingPayments.CashSum = this.valorPago;
            incomingPayments.JournalRemarks = 'Parcela de complemento de reserva pago';
    
            PagamentosRecebidosSAPCallout.PaymentInvoices itemPayment = new PagamentosRecebidosSAPCallout.PaymentInvoices();
            itemPayment.DocEntry = this.complementoSAP.DocEntry__c;
            itemPayment.InvoiceType = 'it_Invoice';
            itemPayment.SumApplied = this.valorPago;
            itemPayment.InstallmentId = 1;
            itemPayment.DistributionRule = '11212200';
    
            incomingPayments.PaymentInvoices = new List<PagamentosRecebidosSAPCallout.PaymentInvoices> { itemPayment };
            this.incomingPaymentsSAPCallout.registrarPagamentoRecebido(incomingPayments);
        }
    }
}