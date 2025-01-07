public class EfetuarProcessoDescontoRetencaoUseCase {
    public static final String ATIVO = 'active';

    public void executar(ParametrosProcesso parametroProcesso) {
        System.debug('EfetuarProcessoDescontoRetencaoUseCase');
        System.enqueueJob(new GerarDesconto(parametroProcesso));
    }

    public class GerarDesconto implements Queueable, Database.AllowsCallouts {
        CaseRepository caseRepo;
        SubscriptionRepository subRepo;
        ItemDeManutencaoRepository itemManutRepo;
        DescontoAssinaturaVindiCallout descontoCallout;
        ParametrosProcesso parametroProcesso;
        Log log;

        Item_de_manutencao__c itemDeManutencao;

        public GerarDesconto(ParametrosProcesso parametroProcesso) {
            this.caseRepo = new CaseRepository();
            this.subRepo = new SubscriptionRepository();
            this.itemManutRepo = new ItemDeManutencaoRepository();
            this.log = new Log();
            this.descontoCallout = new DescontoAssinaturaVindiCallout(log);
            this.parametroProcesso = parametroProcesso;
        }

        public void execute(QueueableContext context) {
            try {
                iniciar();
            }
            catch (Exception e) {
                System.debug(e.getStackTraceString());
                new Log().excecao(e);
            }
        }

        private void iniciar() {
            SBQQ__Subscription__c assinatura = subRepo.obterPorId(this.parametroProcesso.idAssinatura);
            Case caso = caseRepo.obterPorId(this.parametroProcesso.idCaso);
            inicializarItemDeManutencao(assinatura, caso);
            realizarOperacoesVindi(assinatura);
            realizarOperacoesSap(assinatura);
            realizarOperacoesSalesforce(assinatura, caso);

            this.log.salvar();
        }

        private void inicializarItemDeManutencao(SBQQ__Subscription__c assinatura, Case caso) {
            // Decimal valorDescontoJaAplicado = 0;
            // AggregateResult[] aggResult = this.itemManutRepo.obterValorTotalDescontoAdicionalAssinatura(assinatura.Id);
            // if (!aggResult.isEmpty()) {
            //     valorDescontoJaAplicado = (Decimal) aggResult[0].get('valorTotal');
            // }

            this.parametroProcesso.valorTotalDesconto = assinatura.Valor_Total_Liquido_da_Assinatura__c / assinatura.SBQQ__QuoteLine__r.CiclosDePagamento__c * (this.parametroProcesso.descontoAplicado / 100) * this.parametroProcesso.ciclosDescontados;

            ItemDeManutencaoFactory factoryItem = new ItemDeManutencaoFactory(assinatura, caso);
            this.itemDeManutencao = factoryItem.definirItemDeDesconto(ItemDeManutencaoTipoDeRegistro.DESCONTO_RETENCAO, 
                                                this.parametroProcesso.ciclosDescontados, 
                                                this.valorTotalDesconto,
                                                this.parametroProcesso.descontoAplicado,
                                                this.valorTotalDesconto / this.parametroProcesso.ciclosDescontados);
        }

        private void realizarOperacoesSalesforce(SBQQ__Subscription__c assinatura, Case caso) {
            Savepoint sp = Database.setSavepoint();
            try {
                atualizarCaso(caso, assinatura);
                this.itemManutRepo.cadastrar(this.itemDeManutencao);
            } catch (Exception ex) {
                Database.rollback(sp);
                throw ex;
            }
        }

        private void atualizarCaso(Case caso, SBQQ__Subscription__c assinatura) {
            if(caso.Desconto_aprovado__c) { return; }

            caso.RecordTypeId = CasoTipoDeRegistro.RETENCAO;
            caso.Assinatura__c = assinatura.Id;
            caseRepo.atualizar(caso);
        }

        private void realizarOperacoesVindi(SBQQ__Subscription__c assinatura) {
            DescontoAssinaturaVindiCallout.Discount desconto = new DescontoAssinaturaVindiCallout.Discount();
            desconto.product_item_id = Integer.valueOf(assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
            desconto.discount_type = 'percentage';
            desconto.percentage = String.valueOf(this.parametroProcesso.descontoAplicado);
            desconto.cycles = Integer.valueOf(this.parametroProcesso.ciclosDescontados);

            DescontoAssinaturaVindiCallout.DiscountResponse descontoResponse = this.descontoCallout.adicionarDescontoNaAssinatura(desconto);
            this.itemDeManutencao.IdVindi__c = descontoResponse?.discount?.id;

            System.debug('realizarOperacoesVindi.descontoResponse' + descontoResponse);
        }

        private void realizarOperacoesSap(SBQQ__Subscription__c assinatura) {
            System.debug('realizarOperacoesSap');
            GerarDescontoDeRetencaoSAPUseCase gerarDescontoSAP = new GerarDescontoDeRetencaoSAPUseCase(assinatura, log, this.parametroProcesso);
            gerarDescontoSAP.iniciar();

            if (gerarDescontoSAP.desconto.pedidoCriado()) {
                this.itemDeManutencao.DocEntry__c = gerarDescontoSAP.desconto.DocEntry;
                this.itemDeManutencao.DocNum__c = gerarDescontoSAP.desconto.DocNum;
                this.itemDeManutencao.TransNum__c = gerarDescontoSAP.desconto.TransNum;
            }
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