//Teste: IntegrarIMDescontoNoSAPTest
public class IntegrarIMDescontoNoSAP {
    Log log;
    TokenSAP token;

    List<Item_de_manutencao__c> itens;

    Map<Integer,ParcelaSAPCallout.Parcelinha> parcelinhasParaDescontar;

    ParcelinhaSAPCallout parcelinhaSAPCallout;
    PagamentosRecebidosSAPCallout pagamentosRecebidosSAPCallout;

    Decimal valorUtilizado = 0;
    Integer ciclosUtilizados = 0;

    public IntegrarIMDescontoNoSAP(List<Item_de_manutencao__c> itens) {
        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);
        this.pagamentosRecebidosSAPCallout = new PagamentosRecebidosSAPCallout(this.log, this.token);
        
        this.itens = itens;
    }

    public void executar() {
        List<Log__c> logsGerados = new List<Log__c>();

        for (Item_de_manutencao__c item : itens) {
            this.log.logs.clear();
            this.parcelinhasParaDescontar = new Map<Integer,ParcelaSAPCallout.Parcelinha>();

            try {
                Boolean podeAplicarDesconto = consultaParcelinhasParaDesconto(item);
                criarIncomingPayments(item);
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            }

            this.log.setContaId(item.Conta__c);
            logsGerados.addAll(this.log.logs);
        }

        insert logsGerados;
        update itens;
    }

    private Boolean consultaParcelinhasParaDesconto(Item_de_manutencao__c item) {
        Date dataCriacao = item.DataCriacaoVindi__c ?? Date.today();
        Decimal ciclosParaUtilizacao = item.CiclosTotais__c;
        ParcelinhaSAPCallout.ParcelinhaResponse response = this.parcelinhaSAPCallout.obterParcelinhas(item.Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c);

        Decimal valorUtilizadoContexto = 0;
        Integer ciclosUtilizadosContexto = 0;

        if (response != null && !response.value.isEmpty()) {
            // parcela unica
            if (response.value.size() == 1 && response.value[0].DocTotal == response.value[0].InsTotal) {
                if (response.value[0].DocTotal - response.value[0].PaidToDate >= item.ValorTotal__c) {
                    return true;
                }

                throw new GenericException('Parcelão com saldo insuficiente para aplicação de desconto');
            }
            
            Integer indexParcelinha = 0;

            // checagem de parcelinhas
            for (ParcelinhaSAPCallout.Parcelinha parcelinha : response.value) {
                String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                Date dataVencParcelinha = Date.valueOf(dataPadrao);
                Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                if (saldoParcelinha > 0 && dataVencParcelinha >= dataCriacao && item.Valor__c <= saldoParcelinha) {
                    ciclosParaUtilizacao--;
                    this.parcelinhasParaDescontar.put(parcelinha.InstlmntID, null);
                    ciclosUtilizadosContexto ++;
                    valorUtilizadoContexto += item.Valor__c;
                } else {
                    // se eu ja tiver consumido um ciclo de desconto e por ventura o proximo nao tiver saldo, quebra o processo.
                    if (ciclosParaUtilizacao != item.CiclosTotais__c) {
                        throw new GenericException('Parcelinha '+parcelinha.InstlmntID.toString()+' com saldo insuficiente para aplicação de desconto. Valor de desconto: ' + item.Valor__c.toString()); 
                    }
                }

                indexParcelinha++;

                if (ciclosParaUtilizacao == 0) { break; }
            }
        }

        //if (ciclosParaUtilizacao == 0) { return true; }
        //
        //throw new GenericException('Não foi possível aplicar desconto em todos os ciclos selecionados/descontados');

        if(ciclosParaUtilizacao > 0){
            valorUtilizado = valorUtilizadoContexto;
            ciclosUtilizados = ciclosUtilizadosContexto;
        }

        return true;
    }

    private void criarIncomingPayments(Item_de_manutencao__c item) {
        PagamentosRecebidosSAPCallout.Desconto response = this.pagamentosRecebidosSAPCallout.registrarPagamentoRecebido(montarPayloadDescontoSAP(item));
        item.DocEntry__c = response.DocEntry;
        item.DocNum__c = response.DocNum;
        item.TransNum__c = response.TransNum;
    }

    private PagamentosRecebidosSAPCallout.Desconto montarPayloadDescontoSAP(Item_de_manutencao__c item) {
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
        Date dataCriacao = item.DataCriacaoVindi__c ?? Date.today();

        PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
        desconto.PaymentInvoices = new List<PagamentosRecebidosSAPCallout.PaymentInvoices>();

        desconto.CardCode = item.Assinatura__r.SBQQ__Account__r.Id_SAP_txt__c ?? item.Assinatura__r.SBQQ__Account__r.Id_SAP__c;
        desconto.BPLID = 1;
        desconto.DocType  = 'C';
        desconto.Remarks = 'ABATIMENTO TX.MANUTENÇÃO';
        desconto.CashAccount = codeSAP.DescontoCashAccount__c;
        desconto.DocDate = String.valueOf(dataCriacao);
        desconto.DueDate = String.valueOf(item.Assinatura__r.SBQQ__Contract__r.EndDate);
        desconto.CashSum = valorUtilizado > 0 ? valorUtilizado : item.ValorTotal__c;
        desconto.JournalRemarks = 'Desconto de retenção na assinatura - ' + item.Name + ' - ' + item.Assinatura__r.Name;

        if (!this.parcelinhasParaDescontar.isEmpty()) {
            for (Integer numParcelinha : this.parcelinhasParaDescontar.keySet()) {
                PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
                paymentInvoices.DocEntry = item.Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c;
                paymentInvoices.InvoiceType = 'it_Invoice';
                if(valorUtilizado > 0){
                    paymentInvoices.SumApplied = valorUtilizado / ciclosUtilizados;
                }else {
                    paymentInvoices.SumApplied = item.ValorTotal__c / item.CiclosTotais__c;
                }
                
                paymentInvoices.InstallmentId = numParcelinha;
                paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
                desconto.PaymentInvoices.add(paymentInvoices);
            }
        } else {
            PagamentosRecebidosSAPCallout.PaymentInvoices paymentInvoices = new PagamentosRecebidosSAPCallout.PaymentInvoices();
            paymentInvoices.DocEntry = item.Assinatura__r.SBQQ__QuoteLine__r.DocEntry__c;
            paymentInvoices.InvoiceType = 'it_Invoice';
            paymentInvoices.SumApplied = desconto.CashSum;
            paymentInvoices.InstallmentId = 1;
            paymentInvoices.DistributionRule = codeSAP.DescontoDistributionRule__c;
            desconto.PaymentInvoices.add(paymentInvoices);
        }

        return desconto;
    }
}