public class EfetuarProcessoDescontoRetencaoUseCase {
    public static final String ATIVO = 'active';

    public void executar(ParametrosProcesso parametroProcesso) {
        System.enqueueJob(new GerarDesconto(parametroProcesso));
    }

    public class GerarDesconto extends EfetuarDescontoAssinaturaAbstract implements Queueable, Database.AllowsCallouts {
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        ParametrosProcesso parametroProcesso;

        Set<String> idsDeFaturasParaCancelar = new Set<String>();
        Set<Integer> ciclosInadimplentesParaReceberDesconto = new Set<Integer>();
        Set<Integer> ciclosParaReceberDescontoNasParcelinhas = new Set<Integer>();
        Map<String, String> mapaDeVencimentosPorPeriodo = new Map<String, String>();
        Map<String, String> mapaDeVencimentosPorCobranca = new Map<String, String>();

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

        protected override void realizarOperacoesVindi() {
            try {
                super.realizarOperacoesVindi();
                obterFaturasInadimplentesNaVindi();
                cancelarFaturasInadimplentes();
                reemitirFaturasParaAplicarDesconto();
                atualizarVencimentosDeFaturasReemitidas();                
            } catch (Exception ex) {
                System.debug('Exception::: ' + ex.getMessage());
                this.log.excecaoSemSalvar(ex);
            }
        }

        private void obterFaturasInadimplentesNaVindi() {
            FaturaVindiCallout.BillResponse billResponse = new FaturaVindiCallout.BillResponse();
            billResponse = faturaVindiCallout.consultarFaturasEmAbertoPorAssinatura(this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c);

            preencherSetDeIdsDasFaturasParaCancelamento(billResponse);
            preencherMapaDeVencimentosPorPeriodo(billResponse);
        }

        private void preencherSetDeIdsDasFaturasParaCancelamento(FaturaVindiCallout.BillResponse billResponse) {

            for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {
                for (FaturaVindiCallout.Charge charge : bill.charges) {
                    if (charge.last_transaction.status == 'rejected') {
                        idsDeFaturasParaCancelar.add(bill.Id);
                    }
                }
            }
        }

        private void preencherMapaDeVencimentosPorPeriodo(FaturaVindiCallout.BillResponse billResponse) {

            for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {
                for (FaturaVindiCallout.Charge charge : bill.charges) {

                    if(charge.status == 'canceled') {
                        continue;
                    }

                    if(!mapaDeVencimentosPorPeriodo.containsKey(bill.period.Id)) {
                        mapaDeVencimentosPorPeriodo.put(bill.period.Id, String.valueOf(charge.due_at));
                    }
                }
            }            
        }

        private void cancelarFaturasInadimplentes() {

            if (!idsDeFaturasParaCancelar.isEmpty()) {
                
                FaturaVindiCallout.BillResponse billResponse = new FaturaVindiCallout.BillResponse();
    
                for(String faturaId : idsDeFaturasParaCancelar) {
                    billResponse = faturaVindiCallout.excluirFatura(faturaId);
                }
            }
        }

        private void reemitirFaturasParaAplicarDesconto() {
            FaturaVindiCallout.BillResponse faturaEmitidaResponse = new FaturaVindiCallout.BillResponse();

            for(String periodoId : mapaDeVencimentosPorPeriodo.keySet()) {
                faturaEmitidaResponse = faturaVindiCallout.emitirFaturaNoPeriodo(periodoId);
                preencherMapaDeVencimentosPorCobranca(faturaEmitidaResponse);
                preencherCiclosInadimplentesParaReceberDesconto(faturaEmitidaResponse);
            }

            
        }

        private void preencherMapaDeVencimentosPorCobranca(FaturaVindiCallout.BillResponse faturaEmitidaResponse) {

            if(!mapaDeVencimentosPorCobranca.containsKey(faturaEmitidaResponse.bill.charges[0].Id)) {
                String vencimento = mapaDeVencimentosPorPeriodo.get(faturaEmitidaResponse.bill.period.Id);
                mapaDeVencimentosPorCobranca.put(faturaEmitidaResponse.bill.charges[0].Id, vencimento);
            }
        }

        private void preencherCiclosInadimplentesParaReceberDesconto(FaturaVindiCallout.BillResponse faturaEmitidaResponse) {
            ciclosInadimplentesParaReceberDesconto.add(Integer.valueOf(faturaEmitidaResponse.bill.period.cycle));
        }

        private void atualizarVencimentosDeFaturasReemitidas() {

            CobrancaVindiCallout.ChargeResponse chargeResponse = new CobrancaVindiCallout.ChargeResponse();

            String body = '';

            for (String chargeId : mapaDeVencimentosPorCobranca.keySet()) {
                body = '{"due_at": " ' + mapaDeVencimentosPorCobranca.get(chargeId) + ' "}';
                chargeResponse = cobrancaVindiCallout.atualizarCobranca(body, chargeId);
            }
        }

        private Integer obterUltimoCiclo() {

            FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarTodasAsFaturasPorAssinatura(this.assinatura.SBQQ__Account__r.Id_Assinatura_Vindi__c);

            Integer ultimoCiclo = 0;

            for(FaturaVindiCallout.BillExtension bill : billResponse.bills) {
                if(Integer.valueOf(bill.period.cycle) > ultimoCiclo) {
                    ultimoCiclo = Integer.valueOf(bill.period.cycle);
                }
            }

            return ultimoCiclo;
        }

        private void preencherCiclosParaReceberDescontoNasParcelinhas() {

            Integer parcelasRestantesParaDesconto = Integer.valueOf(Math.abs((Decimal)(ciclosInadimplentesParaReceberDesconto.size() - this.ciclosDescontados)));

            Integer ultimoCiclo = obterUltimoCiclo();

            ciclosParaReceberDescontoNasParcelinhas.addAll(ciclosInadimplentesParaReceberDesconto);

            for (Integer index = 0; index < parcelasRestantesParaDesconto; index++) {
                ultimoCiclo++;
                ciclosParaReceberDescontoNasParcelinhas.add(ultimoCiclo);
            }
        }

        protected override void realizarOperacoesSAP() {
            preencherCiclosParaReceberDescontoNasParcelinhas();
            PagamentosRecebidosSAPCallout.Desconto desconto = new PagamentosRecebidosSAPCallout.Desconto();
            desconto = montarPayloadDescontoSAP();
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
    
            if (!ciclosParaReceberDescontoNasParcelinhas.isEmpty()) {
                for (Integer numParcelinha : ciclosParaReceberDescontoNasParcelinhas) {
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